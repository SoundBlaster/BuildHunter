#if DEBUG
import Foundation
import SpecLinkRuntime
import Synchronization
import Testing
@testable import BuildHunter

private struct ChannelSource: ScanEventSource {
    let channel = ScanEventChannel(capacity: 8)

    func events(for generation: UInt64, target: URL?) -> AsyncStream<ScanEvent> {
        channel.makeStream(onClose: {})
    }

    func cancel(generation: UInt64) {}
}

// Project immediately. Failure text and the event payload never enter the recorder.
private enum Outcome: UInt32, Sendable {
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
        if case .finished(_, let result) = event { self.init(result) }
        else { self = .nonTerminal }
    }
}

private struct Run: Equatable, Sendable {
    let window: UUID
    let report: UUID
    let generation: UInt64

    @MainActor init(_ model: WindowScanModel) {
        window = model.id
        report = model.reportID
        generation = model.generation
    }
}

private struct Receipt: Equatable {
    let run: Run
    let generation: UInt64
    let input: Outcome
    let warningCount: Int
}

private enum Fault: Sendable {
    case none, substituteSuccess, substituteChanges, closed, discard, stale

    func bind(_ original: ScanEvent) -> ScanEvent {
        switch self {
        case .substituteSuccess: .finished(generation: original.generation, result: .completed)
        case .substituteChanges: .finished(generation: original.generation, result: .completedWithChanges)
        default: original
        }
    }
}

/// A fresh, single-terminal channel per operation. Only the local synchronous
/// send is a SpecLink call. Model observations are independent across the queue.
private final class TerminalTrace: Sendable {
    let run: Run
    private let buffer = Mutex<[DecisionSample]>([])

    init(run: Run) { self.run = run }

    func probe(_ fault: Fault) -> RustScanBridgeContext.TerminalProbe {
        let recording = DecisionRecording<ScanTerminalResult, ScanEvent, Bool>(
            operationID: run.report,
            decision: { Outcome($0).rawValue },
            input: { Outcome($0).rawValue },
            output: { $0 ? 1 : 0 },
            offer: { [self] sample in
                buffer.withLock { samples in
                    guard samples.count < 3 else { return false }
                    samples.append(sample)
                    return true
                }
            },
            dropped: { _ in Issue.record("Terminal trace dropped a sample") })
        return { [self] decision, original, send in
            let accepted = DecisionFlow.observe(recording, decide: { decision }, bind: { _ in fault.bind(original) }) { event in
                #expect(event.generation == run.generation)
                return send(event)
            }
            #expect(accepted == (fault != .closed))
        }
    }

    func verify(choice: Outcome, offered: Outcome, accepted: Bool) throws {
        let samples = buffer.withLock { $0 }
        try #require(samples.count == 3)
        guard case .decision(let reference) = samples[0].point.link else {
            Issue.record("Missing terminal decision")
            return
        }
        #expect(reference.operationID == run.report)
        #expect(samples[1].point.follows(samples[0].point))
        #expect(samples[2].point.follows(samples[1].point))
        #expect(samples.map(\.code) == [choice.rawValue, offered.rawValue, accepted ? 1 : 0])
        #expect((samples[0].code != samples[1].code) == (choice != offered))
    }
}

@MainActor
struct TerminalDeliveryTests {
    @Test("A lossy display path overrides both Rust success statuses", arguments: [UInt32(0), 4])
    func invalidUTF8Delivery(status: UInt32) async throws {
        try await check(status: status, lossy: true, fault: .none, expected: .failed, phase: .incomplete)
    }

    @Test("A bridge warning masks a substituted success", arguments: [UInt32(0), 4])
    func hiddenSubstitution(status: UInt32) async throws {
        try await check(status: status, lossy: true, fault: .substituteSuccess, expected: .completed, phase: .incomplete)
    }

    @Test("A substituted change result produces false success", arguments: [UInt32(0), 4])
    func visibleSubstitution(status: UInt32) async throws {
        try await check(status: status, lossy: true, fault: .substituteChanges, expected: .changed, phase: .completed)
    }

    @Test("A clean bridge preserves success")
    func cleanDelivery() async throws {
        try await check(status: 0, lossy: false, fault: .none, expected: .completed, phase: .completed)
        try await check(status: 4, lossy: false, fault: .none, expected: .changed, phase: .completed)
    }

    @Test("Closing before send rejects the terminal")
    func closedChannel() async throws {
        try await check(status: 0, lossy: true, fault: .closed, expected: .failed, phase: .incomplete)
    }

    @Test("Closing after acceptance discards buffered events")
    func abandonedStream() async throws {
        try await check(status: 0, lossy: true, fault: .discard, expected: .failed, phase: .incomplete)
    }

    @Test("The stream filters an old generation before apply")
    func staleStream() async throws {
        try await check(status: 0, lossy: true, fault: .stale, expected: .failed, phase: .incomplete)
    }

    private func check(status: UInt32, lossy: Bool, fault: Fault, expected: Outcome, phase: ScanPhase) async throws {
        let source = ChannelSource()
        let model = WindowScanModel(source: source)
        if fault == .stale { model.showMockState(.scanning) }
        let previous = fault == .stale ? Run(model) : nil
        model.acceptDemoTarget(named: "Fixture")
        let run = Run(model)
        var inputs: [Receipt] = []
        var applied: [ScanPhase] = []
        model.terminalInput = { [unowned model] generation, result in
            inputs.append(Receipt(run: Run(model), generation: generation, input: Outcome(result),
                                  warningCount: model.warnings.count))
        }
        model.terminalApplied = { applied.append($0) }

        let origin = previous ?? run
        let trace = TerminalTrace(run: origin)
        let generation = origin.generation
        let context = RustScanBridgeContext(generation: generation, channel: source.channel,
                                            terminalProbe: trace.probe(fault))
        let bytes = try lossy ? MigrationParityTests().invalidPathFixture() : Array("build".utf8)
        MigrationParityTests.discover(bytes, in: context)
        // Finish the row first so a partial measurement cannot hide a missing warning.
        var size = BHScanEvent()
        size.event_type = 2
        size.artifact_id = 1
        size.bytes = 1
        withUnsafePointer(to: &size, context.handle)
        // No suspension until after close. The MainActor consumer cannot drain early.
        if fault == .closed { source.channel.close() }
        context.finish(status: status)
        if fault == .discard { source.channel.close() }
        await model.waitForCurrentScan()

        try trace.verify(choice: lossy ? .failed : expected, offered: expected, accepted: fault != .closed)
        #expect(Run(model) == run)
        #expect(model.phase == phase)
        switch fault {
        case .closed, .discard, .stale:
            if fault == .stale {
                #expect(origin.window == run.window)
                #expect(origin.report != run.report)
                #expect(origin.generation < run.generation)
            }
            #expect(inputs.isEmpty)
            #expect(applied.isEmpty)
            #expect(model.rows.isEmpty)
            #expect(model.warnings.count == 1) // missing-terminal fallback
        default:
            #expect(model.rows.first?.size == .measured(1))
            #expect(inputs == [Receipt(run: run, generation: generation, input: expected, warningCount: lossy ? 1 : 0)])
            #expect(applied == [phase])
            #expect(model.warnings.count == (expected == .failed ? 2 : lossy ? 1 : 0))
        }
    }

    @Test("A stale terminal reaching apply is observed before its guard and never reduced")
    func staleApply() async {
        let source = ChannelSource()
        let model = WindowScanModel(source: source)
        model.showMockState(.scanning)
        let previous = Run(model)
        model.acceptDemoTarget(named: "Second")
        let current = Run(model)
        #expect(current.window == previous.window)
        #expect(current.report != previous.report)
        var inputs: [UInt64] = []
        var applied: [ScanPhase] = []
        model.terminalInput = { generation, _ in inputs.append(generation) }
        model.terminalApplied = { applied.append($0) }
        model.apply(.finished(generation: previous.generation, result: .stopped))
        #expect(inputs == [previous.generation])
        #expect(applied.isEmpty)
        #expect(model.phase == .scanning)
        source.channel.send(.finished(generation: current.generation, result: .completed))
        source.channel.finish()
        await model.waitForCurrentScan()
        #expect(inputs == [previous.generation, current.generation])
        #expect(applied == [.completed])
    }
}
#endif
