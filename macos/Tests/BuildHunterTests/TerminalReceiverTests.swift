#if DEBUG
import CryptoKit
import Foundation
import SpecLinkRuntime
import Synchronization
import Testing
@testable import BuildHunter

private struct TerminalReceiverSource: ScanEventSource {
    let channel = ScanEventChannel(capacity: 8)

    func events(for generation: UInt64, target: URL?) -> AsyncStream<ScanEvent> {
        channel.makeStream(onClose: {})
    }

    func cancel(generation: UInt64) {}
}

private enum TerminalCode: UInt32, Sendable {
    case failed = 1, completed, changed, stopped, nonTerminal

    init(_ result: ScanTerminalResult) {
        self = switch result {
        case .failed: .failed
        case .completed: .completed
        case .completedWithChanges: .changed
        case .stopped: .stopped
        }
    }

    init(_ event: ScanEvent) {
        if let result = event.terminalResult { self.init(result) }
        else { self = .nonTerminal }
    }
}

/// The job and event address are allocated from product state before the bridge runs.
/// A new generation can retain its report. A new report can retain its window.
private struct Session: Hashable, Sendable {
    let window: UUID
    let report: UUID
    let generation: UInt64

    @MainActor init(_ model: WindowScanModel) {
        window = model.id
        report = model.reportID
        generation = model.generation
    }
}

@MainActor
private final class ReceiverIDs {
    private var ids: [Session: UUID] = [:]

    func identify(_ value: Session) -> UUID {
        if let previous = ids[value] { return previous }
        let fresh = UUID()
        ids[value] = fresh
        return fresh
    }
}

private struct Intent: Sendable {
    let run: UUID
    let job = UUID()
    let dispatch = UUID()
    let current: Session
    let address: UUID

    @MainActor init(run: UUID, receiver: WindowScanModel, ids: ReceiverIDs) {
        self.run = run
        current = Session(receiver)
        address = ids.identify(current)
    }
}

private final class JournalBuffer: Sendable {
    enum Mode: Sendable { case enabled, omitReturn, disabled }

    private struct Storage: Sendable {
        var events: [DeliveryEvent] = []
        var dropped = 0
    }

    private let storage = Mutex(Storage())

    func recorder(for intent: Intent, mode: Mode) -> DeliveryRecording {
        guard mode != .disabled else { return .disabled }
        return DeliveryRecording(
            run: intent.run, operation: intent.current.report, job: intent.job,
            offer: { [self] event in
                if mode == .omitReturn, case .sample(_, let sample) = event,
                   case .output = sample.point.link { return false }
                return storage.withLock { tape in
                    guard tape.events.count < 64 else { return false }
                    tape.events.append(event)
                    return true
                }
            }, dropped: { [self] _ in storage.withLock { $0.dropped += 1 } })
    }

    func snapshot() -> (DeliveryJournal, Int) {
        storage.withLock { (DeliveryJournal(events: $0.events), $0.dropped) }
    }
}

private struct Outgoing: TerminalStamp {
    let recording: DeliveryRecording
    let message: DeliveryMessage

    func discard() { recording.discard(message) }
}

private struct Incoming: TerminalStamp {
    let read: DeliveryRead
    func discard() { Issue.record("A deferred read cannot be in the channel") }
}

@MainActor
private final class Observer: TerminalObserver {
    let ids: ReceiverIDs
    let recorder: DeliveryRecording
    private(set) var reductions = 0
    private(set) var inputs: [TerminalCode] = []
    private(set) var refusals = 0
    private(set) var receivers: [Session] = []

    init(ids: ReceiverIDs, recorder: DeliveryRecording) {
        self.ids = ids
        self.recorder = recorder
    }

    func read(_ event: ScanEvent) -> any TerminalStamp {
        let message = (event.stamp as? Outgoing)?.message ?? .unlinked
        return Incoming(read: recorder.read(message, code: TerminalCode(event).rawValue))
    }

    func filter(_ stamp: any TerminalStamp) {
        (stamp as? Incoming)?.read.filter()
    }

    func enter(_ event: ScanEvent, receiver: WindowScanModel) -> TerminalEffect {
        let actual = Session(receiver)
        receivers.append(actual)
        inputs.append(TerminalCode(event))
        let read = (event.stamp as? Incoming)?.read ?? .unlinked
        let invocation = read.enter(receiver: ids.identify(actual), code: TerminalCode(event).rawValue)
        return TerminalEffect(refuse: { [self] in
            refusals += 1
            invocation.refuse()
        }, write: { [self] in
            reductions += 1
            invocation.write()
        })
    }
}

private struct Producer: Sendable {
    let intent: Intent
    let recording: DeliveryRecording
    let key: UUID
    let omitStamp: Bool
    let substitute: ScanTerminalResult?
    let accepted: Bool

    func probe() -> RustScanBridgeContext.TerminalProbe {
        { choice, original, send in
            let sent = recording.send(
                decide: { choice },
                bind: { _ -> ScanEvent in
                    guard let result = original.terminalResult, !omitStamp else { return original }
                    let message = recording.message(dispatch: key, address: intent.address,
                                                    generation: Int(original.generation))
                    return .finished(generation: original.generation, result: substitute ?? result,
                                     stamp: Outgoing(recording: recording, message: message))
                },
                decision: { TerminalCode($0).rawValue }, input: { TerminalCode($0).rawValue },
                message: { ($0.stamp as? Outgoing)?.message ?? .unlinked },
                consume: send)
            #expect(sent == accepted)
        }
    }
}

private final class ReceiverBundle: NSObject {}

// CI uploads its result bundle. Keep the replay attachments local.
private func record(_ bytes: Data, named name: String) {
    if ProcessInfo.processInfo.environment["CI"] == nil {
        Attachment.record(bytes, named: name)
    }
}

private func digest(_ data: Data) -> String {
    "sha256:" + SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
}

/// Prepare and attach the plan before the first decision. The role selection is
/// fixed by the client. No journal is needed to construct any expected field.
private struct Preflight {
    let passport: Data
    let revision: String
    let artifact: String

    init() throws {
        let bundle = Bundle(for: ReceiverBundle.self)
        let url = try #require(bundle.url(forResource: "passport", withExtension: "json"))
        passport = try Data(contentsOf: url)
        let document = try JSONSerialization.jsonObject(with: passport) as? [String: Any]
        let fields = document?["spec"] as? [String: Any]
        let code = fields?["implementation"] as? [String: Any]
        let elements = try #require(code?["elements"] as? [[String: Any]])
        let revisions = elements.flatMap { ($0["anchors"] as? [[String: String]]) ?? [] }
            .compactMap { $0["revision"] }
        try #require(revisions.count == 5 && Set(revisions).count == 1)
        revision = try #require(revisions.first)
        let executable = try #require(bundle.executableURL)
        artifact = try digest(Data(contentsOf: executable, options: .mappedIfSafe))
    }

    func pin(_ name: String, _ intents: [Intent]) throws {
        let first = try #require(intents.first)
        var roles: [String: [String: String]] = [:]
        for role in ["decision", "send", "read", "entry", "effect"] {
            roles[role] = ["element": "terminal-" + role, "probe": "bh.terminal." + role]
        }
        for (i, intent) in intents.enumerated() {
            let job: [String: Any] = [
                "id": intent.job.uuidString, "dispatch": intent.dispatch.uuidString,
                "receiver": intent.address.uuidString, "generation": Int(intent.current.generation),
                "policy": ["oneWrite": [String: String]()]
            ]
            let plan: [String: Any] = [
                "profile": "receiver_write_v1", "scope": "observed_use", "mapping": "local",
                "binding": "terminal-write", "criterion": "active-report-write", "roles": roles,
                "run": first.run.uuidString, "operation": intent.current.report.uuidString,
                "jobs": [job], "codes": [1, 2, 3, 4], "revision": revision,
                "artifactDigest": artifact, "passportDigest": digest(passport)
            ]
            let bytes = try JSONSerialization.data(withJSONObject: plan, options: [.sortedKeys])
            let key = name + (i == 0 ? "-A" : "-B")
            record(Data(digest(bytes).utf8), named: key + ".sha256")
            record(bytes, named: key + ".plan.json")
        }
    }
}

private extension JournalBuffer {
    func save(_ name: String, drops: Int = 0) throws {
        let (journal, count) = snapshot()
        #expect(count == drops)
        let bytes = try JSONEncoder().encode(journal)
        record(bytes, named: name + ".journal.json")
        #expect(try JSONDecoder().decode(DeliveryJournal.self, from: bytes) == journal)
    }
}

@MainActor
private final class Lane {
    let source = TerminalReceiverSource()
    let model: WindowScanModel
    let observer: Observer
    let intent: Intent
    let recording: DeliveryRecording
    let old: Session?
    let active: Session

    init(run: UUID, ids: ReceiverIDs, buffer: JournalBuffer, mode: JournalBuffer.Mode = .enabled,
         replace: Bool = false, stale: Bool = false) {
        let window = WindowScanModel(source: source)
        if replace || stale { window.showMockState(.scanning) }
        old = replace || stale ? Session(window) : nil
        let previous = stale ? Intent(run: run, receiver: window, ids: ids) : nil
        window.acceptDemoTarget(named: "Fixture")
        model = window
        active = Session(window)
        let planned = previous ?? Intent(run: run, receiver: window, ids: ids)
        intent = planned
        recording = buffer.recorder(for: planned, mode: mode)
        observer = Observer(ids: ids, recorder: recording)
        window.terminalObserver = observer
    }

    func prepare(_ variant: Variant, peer: Lane) throws -> RustScanBridgeContext {
        let channel = (variant == .cross ? peer : self).source.channel
        let producer = Producer(intent: intent, recording: recording,
                                key: variant == .keys ? peer.intent.dispatch : intent.dispatch,
                                omitStamp: variant == .unbound, substitute: variant.substitution,
                                accepted: variant != .decline)
        let context = RustScanBridgeContext(generation: intent.current.generation,
                                            channel: channel, terminalProbe: producer.probe())
        let bytes = try variant == .clean ? Array("build".utf8) : MigrationParityTests().invalidPathFixture()
        MigrationParityTests.discover(bytes, in: context)
        var size = BHScanEvent()
        size.event_type = 2
        size.artifact_id = 1
        size.bytes = 1
        withUnsafePointer(to: &size, context.handle)
        if variant == .mask || variant == .lost {
            model.reconstruct = { original in
                #expect(TerminalCode(original) == .failed)
                if variant == .lost, let result = original.terminalResult {
                    return .finished(generation: original.generation, result: result)
                }
                return .finished(generation: original.generation, result: .completed,
                                 stamp: original.stamp)
            }
        }
        return context
    }

    func rejectDirect() throws {
        let stale = try #require(old)
        #expect(stale.window == model.id && stale.report != model.reportID && stale.generation < model.generation)
        #expect(observer.ids.identify(stale) != intent.address)
        model.apply(.finished(generation: stale.generation, result: .stopped))
        #expect(model.phase == .scanning)
        #expect(observer.refusals == 1 && observer.reductions == 0)
        #expect(observer.inputs == [.stopped])
    }

    func check(_ variant: Variant, status: UInt32) async {
        await model.waitForCurrentScan()
        let fallback = [.decline, .discard, .stale].contains(variant)
        let changed = variant == .visible
        let clean = variant == .clean
        let phase: ScanPhase = clean || changed ? .completed : .incomplete
        let warnings: Int = switch variant {
        case .clean: 0
        case .decline, .discard, .stale, .before, .visible, .mask: 1
        default: 2
        }
        #expect(Session(model) == active)
        if variant == .stale { #expect(intent.current.generation < active.generation) }
        #expect(model.phase == phase)
        #expect(model.warnings.count == warnings)
        #expect(observer.reductions == (fallback ? 0 : 1))
        #expect(observer.receivers.allSatisfy { $0 == active })
        #expect(observer.refusals == (variant == .direct ? 1 : 0))
        if fallback {
            #expect(observer.inputs.isEmpty && model.rows.isEmpty)
        } else {
            let actual: TerminalCode = switch variant {
            case .clean: status == 4 ? .changed : .completed
            case .before, .mask: .completed
            case .visible: .changed
            default: .failed
            }
            let inputs: [TerminalCode] = variant == .direct ? [.stopped, actual] : [actual]
            #expect(observer.inputs == inputs)
            #expect(model.rows.first?.size == .measured(1))
        }
    }
}

private enum Variant: String, CaseIterable, Sendable {
    case normal, lossy, clean, before, visible, mask, keys, cross
    case decline, discard, stale, direct, lost, drop, off, unbound

    var substitution: ScanTerminalResult? {
        switch self {
        case .before: .completed
        case .visible: .completedWithChanges
        default: nil
        }
    }

    var mode: JournalBuffer.Mode {
        switch self {
        case .off: .disabled
        case .drop: .omitReturn
        default: .enabled
        }
    }
}

@MainActor
struct TerminalReceiverTests {
    @Test(arguments: Variant.allCases)
    fileprivate func pair(_ variant: Variant) async throws {
        let ids = ReceiverIDs()
        let tape = JournalBuffer()
        let run = UUID()
        func fresh() -> Lane {
            Lane(run: run, ids: ids, buffer: tape, mode: variant.mode,
                 replace: variant == .direct, stale: variant == .stale)
        }
        let a = fresh()
        let b = fresh()
        #expect(a.model.id != b.model.id && a.model.reportID != b.model.reportID)
        #expect(a.model.generation == b.model.generation)
        #expect(a.intent.address != b.intent.address && a.intent.dispatch != b.intent.dispatch)
        let name = variant.rawValue
        try Preflight().pin(name, [a.intent, b.intent])
        if variant == .direct {
            try a.rejectDirect()
            try b.rejectDirect()
            #expect(tape.snapshot().0.events.isEmpty)
            let facts = try [a, b].map { lane in
                let observed = try #require(lane.observer.inputs.first)
                return ["sent": tape.snapshot().0.events.count, "input": Int(observed.rawValue),
                 "refused": lane.observer.refusals, "writes": lane.observer.reductions]
            }
            record(try JSONSerialization.data(withJSONObject: facts), named: name + ".direct.json")
        }

        // Freeze A outside the lock. B consumes its warnings and then parks on
        // the next read. Both terminal offers complete before either reduction.
        let (gate, resume) = AsyncStream<Void>.makeStream()
        defer { resume.finish() }
        a.model.beforeDrain = { for await _ in gate { break } }
        let (secondGate, unblock) = AsyncStream<Void>.makeStream()
        defer { unblock.finish() }
        if variant == .lossy {
            b.model.beforeDrain = { for await _ in secondGate { break } }
        }
        let first = try a.prepare(variant, peer: b)
        let second = try b.prepare(variant, peer: a)
        // The serial control has two buffered messages. Closing or discarding
        // also requires both readers to stay outside next() until after close.
        if variant == .decline || variant == .discard || variant == .lossy {
            for (lane, context, status) in [(a, first, UInt32(0)), (b, second, UInt32(4))] {
                if variant == .decline { lane.source.channel.close() }
                context.finish(status: status)
                if variant == .discard { lane.source.channel.close() }
            }
        } else {
            let deadline = ContinuousClock.now + .seconds(5)
            while !b.source.channel.hasWaitingReader {
                try #require(ContinuousClock.now < deadline)
                await Task.yield()
            }
            #expect(!a.source.channel.hasWaitingReader)
            let buffered = variant == .cross ? second : first
            let waiting = variant == .cross ? first : second
            buffered.finish(status: variant == .cross ? 4 : 0)
            #expect(a.source.channel.bufferedCount > 0)
            waiting.finish(status: variant == .cross ? 0 : 4)
            #expect(b.source.channel.bufferedCount == 0)
        }
        if variant == .lossy {
            resume.finish()
            await a.check(variant, status: 0)
            #expect(b.model.phase == .scanning && b.observer.reductions == 0)
            unblock.finish()
            await b.check(variant, status: 4)
        } else {
            await b.check(variant, status: variant == .cross ? 0 : 4)
            #expect(a.model.phase == .scanning && a.observer.reductions == 0)
            resume.finish()
            await a.check(variant, status: variant == .cross ? 4 : 0)
        }
        let entries = tape.snapshot().0.events
        // Positive controls for the recorder itself. Red cases are reviewed by the Host.
        if [.normal, .lossy, .clean, .direct].contains(variant) {
            let effects = entries.compactMap { event -> UUID? in
                if case .write(let invocation) = event { return invocation.operation }
                return nil
            }
            let order = variant == .lossy ? [a, b] : [b, a]
            #expect(effects == order.map { $0.intent.current.report })
        }
        if variant == .off { #expect(entries.isEmpty) }
        if variant == .lost {
            #expect(entries.filter { if case .read = $0 { true } else { false } }.count == 2)
            #expect(!entries.contains { if case .entry = $0 { true } else { false } })
        }
        if [.normal, .off, .drop].contains(variant) {
            #expect(a.model.rows.map(\.size) == b.model.rows.map(\.size))
            #expect(a.model.warnings == b.model.warnings)
        }
        try tape.save(name, drops: variant == .drop ? 2 : 0)
    }

    @Test func retainedReportChangesAddressOnStop() async {
        let ids = ReceiverIDs()
        let lane = Lane(run: UUID(), ids: ids, buffer: JournalBuffer())
        lane.model.stop()
        await lane.model.waitForCurrentScan()
        let stopped = Session(lane.model)
        #expect(stopped.window == lane.intent.current.window && stopped.report == lane.intent.current.report)
        #expect(stopped.generation != lane.intent.current.generation)
        #expect(ids.identify(stopped) != lane.intent.address)
    }
}
#endif