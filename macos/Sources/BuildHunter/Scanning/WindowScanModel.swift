import Foundation
import Observation

@MainActor
@Observable
final class WindowScanModel {
    let id = UUID()
    private(set) var targetName: String?
    private(set) var targetURL: URL?
    private(set) var rows: [ScanRow] = []
    private(set) var warnings: [String] = []
    private(set) var catalogMetadata: ScanCatalogMetadata?
    private(set) var diagnostics: [ScanDiagnostic] = []
    private(set) var unsafePathPrefixes: Set<String> = []
    private(set) var profile = ScanProfileHistory()
    private(set) var generation: UInt64 = 0
    private(set) var phase: ScanPhase = .idle
    /// Filter IDs the current report was scanned without, captured when its scan began.
    private(set) var excludedFilterIDs: Set<String> = []
    var isScanning: Bool { phase == .scanning }
    var isChoosingFolder = false
    @ObservationIgnored private(set) var reportRevision: UInt64 = 0
    @ObservationIgnored private(set) var reportID = UUID()

    private let artifactSource: any ScanEventSource
    private let gitSource: RustScanEventSource
    private(set) var gitStorage = false
    private var source: any ScanEventSource { gitStorage ? gitSource : artifactSource }
    private let filterSettings: SearchFilterSettings
    private var scanTask: Task<Void, Never>?
    @ObservationIgnored private var rowIndices: [UUID: Int] = [:]
    /// Mirrors `warnings` so deduplication stays O(1) for scans with many unreadable paths.
    @ObservationIgnored private var warningSet: Set<String> = []
    /// Exact paths travel separately from display text. Ambiguous duplicate messages lose their action.
    private var warningPaths: [String: String] = [:]

    init(source: any ScanEventSource = RustScanEventSource(), filterSettings: SearchFilterSettings = .shared,
         gitStrategies: GitScanStrategies = .init()) {
        self.gitSource = RustScanEventSource(gitStorage: true, gitStrategies: gitStrategies)
        self.artifactSource = source
        self.filterSettings = filterSettings
    }

    func selectGitStorage(_ enabled: Bool) {
        guard !isScanning, enabled != gitStorage else { return }
        gitStorage = enabled
        if targetURL != nil { rescan() }
    }

    func acceptDemoTarget(named name: String) {
        replaceTarget(name: name, url: nil)
    }

    func accept(target url: URL) {
        replaceTarget(name: url.lastPathComponent, url: url)
    }

    private func replaceTarget(name: String, url: URL?) {
        source.cancel(generation: generation)
        scanTask?.cancel()
        generation &+= 1
        targetName = name
        targetURL = url
        clearReport()
        beginScan()
    }

#if DEBUG
    func showMockState(_ mockState: MockScanState) {
        scanTask?.cancel()
        source.cancel(generation: generation)
        generation &+= 1
        gitStorage = false
        targetName = mockState.targetName
        targetURL = nil
        clearReport()
        excludedFilterIDs = []
        phase = mockState.targetName == nil ? .idle : .scanning

        guard targetName != nil else { return }
        let activeGeneration = generation
        for artifact in mockState.artifacts {
            apply(.discovered(generation: activeGeneration, artifact: artifact))
        }
        for (artifact, bytes) in mockState.completedArtifacts {
            apply(.completed(generation: activeGeneration, artifactID: artifact.id, bytes: bytes))
        }
        for warning in mockState.warnings {
            apply(.warning(generation: activeGeneration, message: warning))
        }
        for sample in mockState.profileSamples {
            apply(.profile(generation: activeGeneration, sample: sample))
        }
        if let terminalResult = mockState.terminalResult {
            apply(.finished(generation: activeGeneration, result: terminalResult))
        }
    }
#endif

    func rescan() {
        guard targetName != nil else { return }
        source.cancel(generation: generation)
        scanTask?.cancel()
        generation &+= 1
        clearReport()
        beginScan()
    }

    func stop() {
        guard phase == .scanning else { return }
        let cancelledGeneration = generation
        generation &+= 1
        let stoppedGeneration = generation
        let stoppedReportID = reportID
        phase = .stopped
        markMeasuringRowsPartial()
        let terminalProfiles = source.stop(generation: cancelledGeneration)
        scanTask?.cancel()
        scanTask = Task { [weak self] in
            var iterator = terminalProfiles.makeAsyncIterator()
            guard let snapshot = await iterator.next(), !Task.isCancelled, let self,
                  self.generation == stoppedGeneration, self.reportID == stoppedReportID,
                  self.phase == .stopped,
                  snapshot.profile.catalogDigest == snapshot.catalog.digest,
                  Set(snapshot.profile.excludedTargetIDs) == Set(snapshot.catalog.excludedTargetIDs),
                  self.catalogMetadata == nil || (snapshot.catalog.digest == self.catalogMetadata?.digest
                    && Set(snapshot.catalog.excludedTargetIDs) == self.excludedFilterIDs) else { return }
            if self.catalogMetadata == nil {
                self.catalogMetadata = snapshot.catalog
                self.filterSettings.useCatalog(snapshot.catalog)
                self.excludedFilterIDs = Set(snapshot.catalog.excludedTargetIDs)
                if !snapshot.rootPathIsExact { self.unsafePathPrefixes.insert("") }
                self.reportRevision &+= 1
            }
            self.profile.ruleProfile = snapshot.profile
        }
    }

#if DEBUG
    // Observe the reducer independently of the producer. A stream can close or
    // filter a stale generation without ever reaching this boundary.
    @ObservationIgnored var terminalInput: ((UInt64, ScanTerminalResult) -> Void)?
    @ObservationIgnored var terminalObserver: (any TerminalObserver)?
    @ObservationIgnored var beforeDrain: (() async -> Void)?
    @ObservationIgnored var reconstruct: ((ScanEvent) -> ScanEvent)?
    @ObservationIgnored var terminalApplied: ((ScanPhase) -> Void)?
#endif

    func apply(_ event: ScanEvent) {
#if DEBUG
        let invocation = event.terminalResult.flatMap { result in
            terminalInput?(event.generation, result)
            return terminalObserver?.enter(event, receiver: self)
        }
#endif
        guard event.generation == generation, phase == .scanning else {
#if DEBUG
            invocation?.refuse()
#endif
            return
        }
        switch event {
        case .catalog(_, let metadata, let rootPathIsExact):
            catalogMetadata = metadata
            filterSettings.useCatalog(metadata)
            excludedFilterIDs = Set(metadata.excludedTargetIDs)
            if !rootPathIsExact { unsafePathPrefixes.insert("") }
            reportRevision &+= 1
        case .diagnostic(_, let diagnostic, let relativePath):
            diagnostics.append(diagnostic)
            appendWarning(diagnostic.message, relativePath: relativePath)
        case .discovered(_, let artifact):
            guard rowIndices[artifact.id] == nil else { return }
            if let prefix = artifact.unsafePathPrefix { unsafePathPrefixes.insert(prefix) }
            rowIndices[artifact.id] = rows.count
            rows.append(ScanRow(id: artifact.id, relativePath: artifact.relativePath,
                                language: artifact.language, kind: artifact.kind, size: artifact.isSymlink ? .notMeasured : .measuring,
                                scannerKind: artifact.scannerKind, targetID: artifact.targetID,
                                catalogDigest: artifact.catalogDigest, unsafePathPrefix: artifact.unsafePathPrefix,
                                isSymlink: artifact.isSymlink, gitParentID: artifact.gitParentID))
            reportRevision &+= 1
        case .sizes(_, let updates):
            var changed = false
            for update in updates {
                guard let index = rowIndices[update.artifactID],
                      rows[index].size.isMeasuring, update.bytes > (rows[index].size.bytes ?? 0) else { continue }
                rows[index].size = .growing(update.bytes)
                changed = true
            }
            if changed { reportRevision &+= 1 }
        case .completed(_, let artifactID, let bytes, let partial):
            guard let index = rowIndices[artifactID] else { return }
            guard rows[index].size.isMeasuring else { return }
            rows[index].size = partial ? .partial(bytes) : .measured(bytes)
            reportRevision &+= 1
        case .profile(_, let sample):
            profile.record(sample)
        case .ruleProfile(_, let value):
            if value.catalogDigest == catalogMetadata?.digest { profile.ruleProfile = value }
        case .warning(_, let message, let relativePath):
            appendWarning(message, relativePath: relativePath)
        case .finished:
            guard let result = event.terminalResult else { return }
            switch result {
            case .completed:
                markMeasuringRowsPartial()
                let hasPartialRows = rows.contains { if case .partial = $0.size { true } else { false } }
                phase = warnings.isEmpty && !hasPartialRows ? .completed : .incomplete
            case .completedWithChanges:
                // The scanner distinguishes expected churn from I/O failures. Keep
                // affected rows partial and notices visible without failing the scan.
                markMeasuringRowsPartial()
                phase = .completed
            case .stopped:
                phase = .stopped
                markMeasuringRowsPartial()
            case .failed(let message):
                appendWarning(message)
                phase = .incomplete
                markMeasuringRowsPartial()
            }
#if DEBUG
            invocation?.write()
            terminalApplied?(phase)
#endif
        }
    }

    func actionURL(for relativePath: String) -> URL? {
        ArtifactFolderLocation.actionURL(root: targetURL, relativePath: relativePath, unsafePrefixes: unsafePathPrefixes)
    }

    func warningActionURL(at index: Int) -> URL? {
        guard warnings.indices.contains(index), let path = warningPaths[warnings[index]] else { return nil }
        return actionURL(for: path)
    }

    func waitForCurrentScan() async {
        await scanTask?.value
    }

    private func clearReport() {
        reportID = UUID()
        rows = []
        profile = ScanProfileHistory()
        rowIndices = [:]
        warnings = []
        catalogMetadata = nil
        diagnostics = []
        unsafePathPrefixes = []
        warningSet = []
        warningPaths = [:]
        reportRevision &+= 1
    }

    private func appendWarning(_ message: String, relativePath: String? = nil) {
        if warningSet.insert(message).inserted {
            warnings.append(message)
            warningPaths[message] = relativePath
        } else if warningPaths[message] != relativePath {
            // Identical formatted text can refer to distinct paths (for example a
            // colon in a filename). Once ambiguous, never restore a guessed action.
            warningPaths[message] = nil
        }
    }

    private func beginScan() {
        phase = .scanning
        excludedFilterIDs = gitStorage ? [] : filterSettings.excludedFilterIDs
        let activeGeneration = generation
        let stream = source.events(for: activeGeneration, target: targetURL)
        scanTask = Task { [weak self] in
#if DEBUG
            await self?.beforeDrain?()
            var terminalRead: (any TerminalStamp)?
#endif
            var terminalResult: ScanTerminalResult?
            var receivedTerminalResult = false
            var eventsSinceRenderCheck = 0
            let renderClock = ContinuousClock()
            var lastRenderPause = renderClock.now
            for await event in stream {
                guard !Task.isCancelled, let self else { return }
#if DEBUG
                let read = event.terminalResult.flatMap { _ in self.terminalObserver?.read(event) }
#endif
                guard event.generation == activeGeneration else {
#if DEBUG
                    if let read { self.terminalObserver?.filter(read) }
#endif
                    continue
                }
                if let result = event.terminalResult {
#if DEBUG
                    terminalRead = read
#endif
                    terminalResult = result
                    receivedTerminalResult = true
                    continue
                }
                if receivedTerminalResult, case .warning = event {
                    self.apply(event)
                    continue
                }
                guard !receivedTerminalResult else { continue }
                self.apply(event)
                guard self.phase == .scanning else { return }
                eventsSinceRenderCheck += 1
                if eventsSinceRenderCheck == 256 {
                    eventsSinceRenderCheck = 0
                    if renderClock.now - lastRenderPause >= .milliseconds(8) {
                        // A perpetually occupied stream can resume synchronously. Park
                        // briefly so the run loop can draw profile frames and accept Stop.
                        do { try await Task.sleep(for: .milliseconds(1)) } catch { return }
                        lastRenderPause = renderClock.now
                    }
                }
            }
            guard !Task.isCancelled, let self,
                  self.generation == activeGeneration, self.phase == .scanning else { return }
            if let terminalResult {
#if DEBUG
                let terminal = ScanEvent.finished(generation: activeGeneration, result: terminalResult, stamp: terminalRead)
                self.apply(self.reconstruct?(terminal) ?? terminal)
#else
                self.apply(.finished(generation: activeGeneration, result: terminalResult))
#endif
                return
            }
            self.appendWarning("Event stream ended before a terminal result.")
            self.phase = .incomplete
            self.markMeasuringRowsPartial()
        }
    }

    private func markMeasuringRowsPartial() {
        rows = rows.map { row in
            var updated = row
            if row.size.isMeasuring {
                updated.size = .partial(row.size.bytes)
            }
            return updated
        }
        reportRevision &+= 1
    }
}

/// Coalesces sorting outside the event reducer and outside SwiftUI body evaluation.
@MainActor
@Observable
final class ScanTableModel {
    private(set) var rows = ScanTableProjection([], by: [], extending: nil)
    var sortOrder: [ScanRowComparator] = [.init(column: .path)]
    @ObservationIgnored private var lastRevision: UInt64?
    @ObservationIgnored private var sourceID: UUID?
    @ObservationIgnored private var reportID: UUID?
    @ObservationIgnored private var appliedOrder: [ScanRowComparator] = []

    func follow(_ scan: WindowScanModel) async {
        while !Task.isCancelled {
            await refresh(from: scan)
            do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
        }
    }

    func refresh(from scan: WindowScanModel) async {
        guard !Task.isCancelled else { return }
        let revision = scan.reportRevision
        let order = sortOrder
        guard sourceID != scan.id || lastRevision != revision || appliedOrder != order else { return }
        let generation = scan.generation
        let input = scan.rows
        // Within one report rows are only appended and only their sizes change, so unless
        // size orders the table, the previous order stays valid for the rows it covers.
        let canMerge = sourceID == scan.id && reportID == scan.reportID && appliedOrder == order
            && !order.contains { $0.column == .size } && rows.count <= input.count
        let previous = canMerge ? rows.sortedIndices : nil
        let worker = Task.detached(priority: .userInitiated) {
            ScanTableProjection(input, by: order, extending: previous)
        }
        let projection = await withTaskCancellationHandler { await worker.value } onCancel: { worker.cancel() }
        guard !Task.isCancelled, generation == scan.generation, order == sortOrder else { return }
        rows = projection
        lastRevision = revision
        sourceID = scan.id
        reportID = scan.reportID
        appliedOrder = order
    }
}

/// Sorted positions refer to the scanner's append-only row array.
struct ScanTableProjection: RandomAccessCollection, Sendable {
    private let source: [ScanRow]
    let sortedIndices: [Int]

    var startIndex: Int { sortedIndices.startIndex }
    var endIndex: Int { sortedIndices.endIndex }

    subscript(position: Int) -> ScanRow { source[sortedIndices[position]] }

    /// A filter of the current sorted projection, sharing the scan's immutable row buffer.
    func repositoriesOnly() -> Self {
        Self(source: source, sortedIndices: sortedIndices.filter { source[$0].isRepository })
    }

    private init(source: [ScanRow], sortedIndices: [Int]) {
        self.source = source
        self.sortedIndices = sortedIndices
    }

    init(_ input: [ScanRow], by order: [ScanRowComparator], extending previous: [Int]?) {
        source = input
        let precedes = { (left: Int, right: Int) in
            ScanRowComparator.areInIncreasingOrder(input[left], input[right], by: order)
        }
        guard let previous else {
            sortedIndices = input.indices.sorted(by: precedes)
            return
        }
        // Only the newly discovered suffix is sorted; each new row is binary-searched into
        // the remaining part of the previous order, which the comparator totally orders.
        var merged: [Int] = []
        merged.reserveCapacity(input.count)
        var lower = previous.startIndex
        for index in (previous.count..<input.count).sorted(by: precedes) {
            var low = lower
            var high = previous.endIndex
            while low < high {
                let middle = (low + high) / 2
                if precedes(previous[middle], index) { low = middle + 1 } else { high = middle }
            }
            merged.append(contentsOf: previous[lower..<low])
            merged.append(index)
            lower = low
        }
        merged.append(contentsOf: previous[lower...])
        sortedIndices = merged
    }
}
