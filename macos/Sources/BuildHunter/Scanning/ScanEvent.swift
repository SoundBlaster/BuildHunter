import Foundation

struct ScanArtifact: Identifiable, Equatable, Sendable {
    let id: UUID
    let relativePath: String
    let language: String
    let kind: ArtifactKind
    /// The scanner's kind name where `kind` merges several (Python `bytecode` and
    /// `metadata` show as Cache); exports keep it so they match `build-hunter --json`.
    var scannerKind: String? = nil
    var targetID: String? = nil
    var catalogDigest: String? = nil
    /// First lossy component in display coordinates; disables actions on it and its descendants.
    var unsafePathPrefix: String? = nil
    /// This entry is a potential match; its target and size were not inspected.
    var isSymlink: Bool = false
    var gitParentID: UUID? = nil
}

enum SizeState: Equatable, Sendable {
    case measuring
    case growing(Int64)
    case measured(Int64)
    case partial(Int64?)
    case notMeasured

    var isMeasuring: Bool {
        switch self {
        case .measuring, .growing: true
        default: false
        }
    }

    var bytes: Int64? {
        switch self {
        case .measured(let value), .growing(let value), .partial(.some(let value)): value
        case .measuring, .partial(nil), .notMeasured: nil
        }
    }
}

enum ScanPhase: Equatable, Sendable {
    case idle
    case scanning
    case completed
    case stopped
    case incomplete
}

enum ScanTerminalResult: Equatable, Sendable {
    case completed
    case completedWithChanges
    case stopped
    case failed(String)
}

struct SizeUpdate: Sendable {
    let artifactID: UUID
    let bytes: Int64
}

#if DEBUG
/// Opaque test data travelling on the queued terminal and then its deferred read.
protocol TerminalStamp: Sendable {
    func discard()
}

@MainActor
protocol TerminalObserver: AnyObject {
    func read(_ event: ScanEvent) -> any TerminalStamp
    func filter(_ stamp: any TerminalStamp)
    func enter(_ event: ScanEvent, receiver: WindowScanModel) -> TerminalEffect
}

struct TerminalEffect {
    let refuse: () -> Void
    let write: () -> Void
}
#endif

enum ScanEvent: Sendable {
    case catalog(generation: UInt64, metadata: ScanCatalogMetadata, rootPathIsExact: Bool)
    case diagnostic(generation: UInt64, diagnostic: ScanDiagnostic, relativePath: String? = nil)
    case discovered(generation: UInt64, artifact: ScanArtifact)
    case sizes(generation: UInt64, updates: [SizeUpdate])
    case completed(generation: UInt64, artifactID: UUID, bytes: Int64, partial: Bool = false)
    case profile(generation: UInt64, sample: ScanProfileSnapshot)
    case ruleProfile(generation: UInt64, profile: ScanRuleProfile)
    /// Only an exact decoded path may be offered as an action; never parse it from message text.
    case warning(generation: UInt64, message: String, relativePath: String? = nil)
#if DEBUG
    case finished(generation: UInt64, result: ScanTerminalResult, stamp: (any TerminalStamp)? = nil)

    var stamp: (any TerminalStamp)? {
        if case .finished(_, _, let stamp) = self { return stamp }
        return nil
    }
#else
    case finished(generation: UInt64, result: ScanTerminalResult)
#endif

    var terminalResult: ScanTerminalResult? {
#if DEBUG
        if case .finished(_, let result, _) = self { return result }
#else
        if case .finished(_, let result) = self { return result }
#endif
        return nil
    }

    var generation: UInt64 {
        switch self {
        case .catalog(let generation, _, _), .diagnostic(let generation, _, _),
             .discovered(let generation, _), .sizes(let generation, _), .completed(let generation, _, _, _),
             .warning(let generation, _, _), .profile(let generation, _), .ruleProfile(let generation, _): generation
#if DEBUG
        case .finished(let generation, _, _): generation
#else
        case .finished(let generation, _): generation
#endif
        }
    }
}

struct ScanRow: Identifiable, Equatable, Sendable {
    let id: UUID
    let relativePath: String
    let language: String
    let kind: ArtifactKind
    var size: SizeState
    /// See `ScanArtifact.scannerKind`.
    var scannerKind: String? = nil
    var targetID: String? = nil
    var catalogDigest: String? = nil
    /// First lossy component in display coordinates; disables actions on it and its descendants.
    var unsafePathPrefix: String? = nil
    var isSymlink: Bool = false
    var gitParentID: UUID? = nil
}

extension ScanRow {
    var displayKind: String {
        guard kind == .gitStorage, let scannerKind else { return kind.rawValue }
        switch scannerKind {
        case "lfs": return "Git LFS"
        case "lfs-objects": return "LFS objects"
        case "git-directory": return "Git directory"
        case "gitfile": return "Git pointer"
        case "git-data": return "Git data"
        case "worktree-data": return "Worktree data"
        case "workspace": return "Working files"
        default: return scannerKind.prefix(1).uppercased() + scannerKind.dropFirst().replacingOccurrences(of: "-", with: " ")
        }
    }

    var isRepository: Bool {
        guard kind == .gitStorage else { return false }
        switch scannerKind {
        case "repository", "worktree", "submodule", "linked-checkout", "bare-repository": return true
        case "git-directory", "worktree-data": return gitParentID == nil
        default: return false
        }
    }
}

/// Table sorting is a projection: the scanner retains its append-only row indices.
struct ScanRowComparator: SortComparator, Sendable {
    enum Column: Hashable, Sendable { case path, size, language, kind }
    let column: Column
    var order: SortOrder = .forward

    func compare(_ lhs: ScanRow, _ rhs: ScanRow) -> ComparisonResult {
        let result: ComparisonResult
        switch column {
        case .path: result = lhs.relativePath.localizedStandardCompare(rhs.relativePath)
        case .language: result = lhs.language.localizedStandardCompare(rhs.language)
        case .kind: result = lhs.displayKind.localizedStandardCompare(rhs.displayKind)
        case .size:
            switch (knownBytes(lhs.size), knownBytes(rhs.size)) {
            case let (.some(left), .some(right)):
                result = left == right ? .orderedSame : left < right ? .orderedAscending : .orderedDescending
            case (.none, .none): return .orderedSame
            case (.none, .some): return .orderedDescending
            case (.some, .none): return .orderedAscending
            }
        }
        guard order == .reverse else { return result }
        return result == .orderedSame ? .orderedSame : result == .orderedAscending ? .orderedDescending : .orderedAscending
    }

    static func sorted(_ rows: [ScanRow], by comparators: [Self]) -> [ScanRow] {
        rows.sorted { areInIncreasingOrder($0, $1, by: comparators) }
    }

    /// A total order: ties fall back to path, then identity.
    static func areInIncreasingOrder(_ first: ScanRow, _ second: ScanRow, by comparators: [Self]) -> Bool {
        for comparator in comparators {
            let comparison = comparator.compare(first, second)
            if comparison != .orderedSame { return comparison == .orderedAscending }
        }
        if first.relativePath != second.relativePath { return first.relativePath < second.relativePath }
        return first.id.uuidString < second.id.uuidString
    }

    private func knownBytes(_ size: SizeState) -> Int64? {
        size.bytes.flatMap { $0 >= 0 ? $0 : nil }
    }
}
