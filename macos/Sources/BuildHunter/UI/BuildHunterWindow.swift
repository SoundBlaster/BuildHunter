import AppKit
import SwiftUI
import NestedA11yIDs
import UniformTypeIdentifiers

@MainActor
enum ArtifactFolderActions {
    static func copyPath(_ url: URL) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(url.path, forType: .string)
    }

    static func reveal(_ url: URL, accessRoot: URL?) -> FinderRevealOutcome {
        let startedAccess = accessRoot?.startAccessingSecurityScopedResource() ?? false
        defer {
            if startedAccess { accessRoot?.stopAccessingSecurityScopedResource() }
        }

        let requested = url.standardizedFileURL
        guard let existingFolder = ArtifactFolderLocation.nearestExistingFolder(to: requested, within: accessRoot)
        else { return .unavailable }
        NSWorkspace.shared.activateFileViewerSelecting([existingFolder])
        return existingFolder.path == requested.path ? .opened : .openedParent(existingFolder)
    }
}

extension View {
    /// The alert shown when "Show in Finder" had to fall back to a parent folder or found none.
    func finderNoticeAlert(_ notice: Binding<String?>) -> some View {
        alert("Folder location", isPresented: Binding(
            get: { notice.wrappedValue != nil },
            set: { if !$0 { notice.wrappedValue = nil } }
        )) {
            Button("OK", role: .cancel) { notice.wrappedValue = nil }
        } message: {
            Text(notice.wrappedValue ?? "")
        }
    }

    func artifactFolderContextMenu(
        url: URL?,
        onReveal: @escaping () -> Void
    ) -> some View {
        contextMenu {
            Button("Show in Finder", systemImage: "folder", action: onReveal)
                .disabled(url == nil)
            Button("Copy Path", systemImage: "document.on.document") {
                if let url { ArtifactFolderActions.copyPath(url) }
            }
            .disabled(url == nil)
        }
    }
}

struct BuildHunterWindow: View {
    @State private var model: WindowScanModel
    @State private var tableModel = ScanTableModel()
    @State private var repositoriesOnly = false
    @State private var isExportWaitingForScan = false
    @State private var exportError: String?
    @Environment(\.openWindow) private var openWindow
    private let windowStore: ScanWindowStore?

    init(model: WindowScanModel = WindowScanModel(), windowStore: ScanWindowStore? = nil) {
        _model = State(initialValue: model)
        self.windowStore = windowStore
    }

    var body: some View {
        VStack(spacing: 0) {
            readOnlyBanner
            if let targetName = model.targetName {
                report(targetName: targetName)
                ScanReportFooter(profile: model.profile, isScanning: model.isScanning, warnings: model.warnings,
                                 showWarnings: showWarnings)
                    .a11yRoot("buildhunter.report")
            } else {
                emptyState
            }
        }
        .frame(minWidth: 760, minHeight: 460)
#if SCREENER_SCREENSHOTS
        .background {
            MacScreenshotProbe(isReady: IsScreenshotReady().isSatisfiedBy(.init(
                isScanning: model.isScanning, isTransitioning: false,
                expectedArtifacts: model.rows.count, displayedArtifacts: tableModel.rows.count)), presentation: "main")
                .allowsHitTesting(false)
        }
#endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                VStack {
                    Button("Diagram", systemImage: "chart.pie.fill") { showDiagram() }
                        .disabled(windowStore == nil)
                        .help("Show a live diagram of this scan")
                        .nestedAccessibilityIdentifier("openDiagram")
                }
                .a11yRoot("buildhunter.toolbar")
            }
            ToolbarItem(placement: .automatic) {
                VStack {
                    Button("Export", systemImage: "square.and.arrow.up") { exportResults() }
                        .disabled(model.targetName == nil)
                        .help("Export results to CSV or JSON (⇧⌘E)")
                        .nestedAccessibilityIdentifier("export")
                }
                .a11yRoot("buildhunter.toolbar")
            }
#if DEBUG
            ToolbarItem(placement: .automatic) {
                VStack {
                    Menu {
                        ForEach(MockScanState.allCases) { mockState in
                            Button(mockState.title) { model.showMockState(mockState) }
                                .nestedAccessibilityIdentifier("scenario.\(mockState.id.rawValue)")
                        }
                    } label: {
                        Label("Mock State", systemImage: "testtube.2")
                    }
                    .nestedAccessibilityIdentifier("mockState")
                }
                .a11yRoot("buildhunter.toolbar")
            }
#endif
        }
        .fileImporter(isPresented: $model.isChoosingFolder, allowedContentTypes: [.folder]) { result in
            if case .success(let url) = result {
                model.accept(target: url)
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            guard let folder = urls.first, folder.hasDirectoryPath else { return false }
            model.accept(target: folder)
            return true
        }
        .onAppear { windowStore?.register(model) }
        .onDisappear {
            model.stop()
            windowStore?.scanWindowClosed(model.id)
        }
        .focusedSceneValue(\.buildHunterOpenFolder, OpenFolderRequest {
            model.isChoosingFolder = true
        })
        .focusedSceneValue(\.buildHunterShowDiagram, ArtifactDiagramRequest {
            showDiagram()
        })
        .focusedSceneValue(\.buildHunterExportResults, model.targetName == nil ? nil : ExportResultsRequest {
            exportResults()
        })
        .alert("Scan in progress", isPresented: $isExportWaitingForScan) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Results can be exported once the scan finishes or after you stop it.")
        }
        .alert("Export failed", isPresented: Binding(
            get: { exportError != nil },
            set: { if !$0 { exportError = nil } }
        )) {
            Button("OK", role: .cancel) { exportError = nil }
        } message: {
            Text(exportError ?? "")
        }
    }

    /// Exports a finished report through a Save panel with format and order options.
    /// While a scan runs, sizes still change, so the command explains why it has to wait.
    private func exportResults() {
        guard let targetName = model.targetName else { return }
        guard let status = ScanReportExport.Status(phase: model.phase) else {
            isExportWaitingForScan = model.isScanning
            return
        }
        // Snapshot the report now; the panel builds the file from these values.
        let rows = model.rows
        let rootURL = model.targetURL
        let warnings = model.warnings
        let excluded = model.excludedFilterIDs
        let elapsed = model.profile.latest?.elapsedSeconds
        let gitStorage = model.gitStorage
        let catalog = model.catalogMetadata
        let diagnostics = model.diagnostics
        let resourceUsage = model.profile.latest?.resourceUsage
        let ruleProfile = model.profile.ruleProfile
        let tableOrder = tableModel.sortOrder
        let version = Self.appVersion
        let panel = ScanResultsExportPanel { order in
            ScanReportExport(rootName: targetName, rootURL: rootURL, status: status, rows: rows, order: order,
                             tableOrder: tableOrder, warnings: warnings, excludedFilterIDs: excluded,
                             elapsedSeconds: elapsed, appVersion: version, catalogMetadata: catalog, diagnostics: diagnostics, resourceUsage: resourceUsage, ruleProfile: ruleProfile, gitStorage: gitStorage)
        }
        let window = NSApp.keyWindow
        Task {
            if let message = await panel.run(on: window) { exportError = message }
        }
    }

    private static var appVersion: String {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? "?"
        let build = info["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }

    private func showDiagram() {
        guard let windowStore else { return }
        windowStore.prepareDiagram(for: model)
        openWindow(id: "artifact-diagram", value: model.id)
    }

    private func showWarnings() {
        guard let windowStore else { return }
        windowStore.prepareWarnings(for: model)
        openWindow(id: "scan-warnings", value: model.id)
    }

    private var readOnlyBanner: some View {
        HStack(spacing: 12) {
            Label {
                if model.gitStorage {
                    Text("Read-only · Sizes include working files and Git history. Child sizes are included in their parent.")
                } else {
                    Text("Read-only scan · artifacts are measured as the folder is traversed.")
                }
            } icon: {
                Image(systemName: "eye.fill")
            }
            .font(.callout.weight(.medium))
            .frame(maxWidth: .infinity, alignment: .leading)
            Picker("Scan mode", selection: Binding(get: { model.gitStorage }, set: {
                repositoriesOnly = false
                tableModel.sortOrder = $0 ? [.init(column: .size, order: .reverse)] : [.init(column: .path)]
                model.selectGitStorage($0)
            })) {
                Text("Build artifacts").tag(false)
                Text("Git").tag(true)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 180)
            .disabled(model.isScanning)
            .help("Switch scan mode and rescan the selected folder")
            .nestedAccessibilityIdentifier("mode")
        }
        .a11yRoot("buildhunter.scan")
        .padding(.horizontal, 18)
        .padding(.vertical, 11)
        .background(.yellow.opacity(0.16))
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Choose a project folder", systemImage: "folder.badge.questionmark")
        } description: {
            if model.gitStorage {
                Text("Choose a folder to find Git repositories and worktrees. Expand a result to inspect its working files, objects, packs and more.")
            } else {
                Text("Drop a folder here or use File → Open Folder… to scan local build artifacts.")
            }
        } actions: {
            Button("Open Folder…", systemImage: "folder.fill") { model.isChoosingFolder = true }
                .keyboardShortcut("o", modifiers: .command)
                .nestedAccessibilityIdentifier("openFolder")
        }
        .a11yRoot("buildhunter.empty")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func report(targetName: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Image(systemName: "folder.fill").accessibilityHidden(true)
                        Text("\(targetName)")
                            .nestedAccessibilityIdentifier("target")
                    }
                    .font(.title2.weight(.semibold))
                    Label {
                        Text(statusDescription)
                            .nestedAccessibilityIdentifier("status")
                    } icon: {
                        Image(systemName: statusSymbolName).accessibilityHidden(true)
                    }
                    .foregroundStyle(.secondary)
                }
                Spacer()
                if model.gitStorage {
                    Toggle("Repositories only", isOn: $repositoriesOnly)
                        .help("List all repositories and worktrees, including those nested inside other projects")
                        .nestedAccessibilityIdentifier("repositoriesOnly")
                }
                if model.isScanning {
                    Button("Stop", systemImage: "stop.circle.fill") { model.stop() }
                } else if model.phase != .idle {
                    Button("Rescan", systemImage: "arrow.clockwise") { model.rescan() }
                }
            }
            .padding(18)
            ArtifactReportTable(scan: model, model: tableModel, repositoriesOnly: repositoriesOnly)
        }
        .a11yRoot("buildhunter.report")
    }

    private var statusDescription: String {
        switch model.phase {
        case .idle: ""
        case .scanning: "Searching…"
        case .completed: "Scan complete"
        case .stopped: "Scan stopped · partial results"
        case .incomplete: "Scan incomplete · review warnings"
        }
    }

    private var statusSymbolName: String {
        switch model.phase {
        case .idle: "folder.fill"
        case .scanning: "hourglass"
        case .completed: "checkmark.circle.fill"
        case .stopped: "ellipsis.circle"
        case .incomplete: "exclamationmark.circle.fill"
        }
    }

}

struct ArtifactReportTable: View {
    let scan: WindowScanModel
    /// Owned by the window, so export can follow the table's sort order.
    @Bindable var model: ScanTableModel
    var repositoriesOnly = false
    @State private var finderNotice: String?

    var body: some View {
        ArtifactNativeTable(rows: scan.gitStorage && repositoriesOnly ? model.rows.repositoriesOnly() : model.rows,
                            grouped: scan.gitStorage && !repositoriesOnly, sortOrder: model.sortOrder, rootURL: scan.targetURL,
                            unsafePathPrefixes: scan.unsafePathPrefixes,
                            onSort: { model.sortOrder = $0 }, onReveal: reveal)
        .nestedAccessibilityIdentifier("table")
        .finderNoticeAlert($finderNotice)
        .overlay {
            if scan.rows.isEmpty && scan.isScanning {
                ProgressView(scan.gitStorage ? "Searching for Git repositories…" : "Searching for build artifacts…")
                    .padding()
                    .background(.regularMaterial, in: .rect(cornerRadius: 10))
            } else if scan.gitStorage && scan.rows.isEmpty && scan.phase == .completed {
                ContentUnavailableView("No Git repositories found", systemImage: "folder.badge.questionmark")
            }
        }
        .task { await model.follow(scan) }
    }

    private func artifactURL(for row: ScanRow) -> URL? {
        scan.actionURL(for: row.relativePath)
    }

    private func reveal(_ row: ScanRow) {
        guard let url = artifactURL(for: row) else { return }
        finderNotice = ArtifactFolderActions.reveal(url, accessRoot: scan.targetURL).notice
    }
}

/// Keep one current data source instead of passing full arrays to SwiftUI's
/// TableRowForEachState.ChildTraits, which can retain historical projections.
private struct ArtifactNativeTable: NSViewRepresentable {
    @Environment(\.accessibilityPrefix) private var accessibilityPrefix
    let rows: ScanTableProjection
    let grouped: Bool
    let sortOrder: [ScanRowComparator]
    let rootURL: URL?
    let unsafePathPrefixes: Set<String>
    let onSort: ([ScanRowComparator]) -> Void
    let onReveal: (ScanRow) -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSScrollView {
        let table = NSOutlineView()
        table.headerView = NSTableHeaderView()
        table.rowHeight = 30
        table.intercellSpacing = NSSize(width: 8, height: 0)
        table.usesAlternatingRowBackgroundColors = true
        table.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
        table.indentationPerLevel = 0
        table.setAccessibilityIdentifier(accessibilityPrefix)
        for (key, title, width, minimum) in [
            ("path", "Path", 360.0, 240.0), ("size", "Size", 125.0, 100.0),
            ("language", "Language", 120.0, 90.0), ("kind", "Kind", 150.0, 110.0)
        ] {
            let column = NSTableColumn(identifier: .init(key))
            column.title = title
            column.width = width
            column.minWidth = minimum
            column.sortDescriptorPrototype = NSSortDescriptor(key: key, ascending: true)
            table.addTableColumn(column)
        }
        table.outlineTableColumn = table.tableColumns.first
        table.dataSource = context.coordinator
        table.delegate = context.coordinator
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = true
        scroll.autohidesScrollers = true
        scroll.documentView = table
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let table = scroll.documentView as? NSOutlineView else { return }
        table.setAccessibilityIdentifier(accessibilityPrefix)
        context.coordinator.update(self, table: table)
    }

    @MainActor
    final class Coordinator: NSObject, NSOutlineViewDataSource, NSOutlineViewDelegate {
        final class Item: NSObject {
            let id: UUID
            var index: Int
            init(id: UUID, index: Int) {
                self.id = id
                self.index = index
            }
        }
        private var rows = ScanTableProjection([], by: [], extending: nil)
        private var items: [Item] = []
        private var branches: [UUID: [Item]] = [:]
        private var roots: [Item] = []
        private var grouped = false
        private var rootURL: URL?
        private var unsafePathPrefixes: Set<String> = []
        private var onSort: (([ScanRowComparator]) -> Void)?
        private var onReveal: ((ScanRow) -> Void)?
        private var isUpdating = false

        func update(_ input: ArtifactNativeTable, table: NSOutlineView) {
            onSort = input.onSort
            onReveal = input.onReveal
            rootURL = input.rootURL
            unsafePathPrefixes = input.unsafePathPrefixes
            isUpdating = true
            defer { isUpdating = false }
            let descriptors = input.sortOrder.map {
                NSSortDescriptor(key: Self.key(for: $0.column), ascending: $0.order == .forward)
            }
            if table.sortDescriptors != descriptors { table.sortDescriptors = descriptors }
            // Index lightweight AppKit items into the shared report projection.
            // Reusing items by ID preserves outline expansion identity.
            let existing = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
            rows = input.rows
            items = rows.enumerated().map { index, row in
                let item = existing[row.id] ?? Item(id: row.id, index: index)
                item.index = index
                return item
            }
            grouped = input.grouped
            table.indentationPerLevel = grouped ? 14 : 0
            branches.removeAll(keepingCapacity: grouped)
            roots = []
            if grouped {
                for item in items {
                    if let parent = rows[item.index].gitParentID {
                        branches[parent, default: []].append(item)
                    } else {
                        roots.append(item)
                    }
                }
            } else {
                roots = items
            }
            table.reloadData()
        }

        private func row(for item: Item) -> ScanRow? {
            guard rows.indices.contains(item.index), rows[item.index].id == item.id else { return nil }
            return rows[item.index]
        }

        private func children(of item: Any?) -> [Item] {
            guard let parent = item as? Item else { return roots }
            return branches[parent.id] ?? []
        }

        func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
            children(of: item).count
        }
        func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
            children(of: item)[index]
        }
        func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
            !children(of: item).isEmpty
        }

        func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView? {
            guard let item = item as? Item, let key = tableColumn?.identifier.rawValue else { return nil }
            guard let row = row(for: item) else { return nil }
            let text: String
            switch key {
            case "size": text = Self.sizeDescription(row.size)
            case "language": text = row.language
            case "kind": text = row.isSymlink
                ? "\(row.displayKind) · \(String(localized: "Symlink · potential match"))" : row.displayKind
            default:
                if grouped, row.gitParentID != nil, let parent = outlineView.parent(forItem: item) as? Item,
                   let parentRow = self.row(for: parent),
                   parentRow.relativePath != ".", row.relativePath.hasPrefix(parentRow.relativePath + "/") {
                    text = String(row.relativePath.dropFirst(parentRow.relativePath.count + 1))
                } else {
                    text = row.relativePath
                }
            }
            let url = ArtifactFolderLocation.actionURL(root: rootURL, relativePath: row.relativePath, unsafePrefixes: unsafePathPrefixes)
            // Capture the action and this row only, never input.rows or a projection.
            let reveal = onReveal
            let cell = ArtifactReportCell(text: text,
                language: key == "language" ? ArtifactLanguage(rawValue: row.language) : nil,
                usesMonospacedDigits: key == "size", folderURL: url, onReveal: { reveal?(row) })
            let identifier = NSUserInterfaceItemIdentifier("artifact-\(key)")
            if let host = outlineView.makeView(withIdentifier: identifier, owner: nil)
                as? NSHostingView<ArtifactReportCell> {
                host.rootView = cell
                return host
            }
            let host = NSHostingView(rootView: cell)
            host.identifier = identifier
            return host
        }

        func outlineView(_ outlineView: NSOutlineView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) {
            guard !isUpdating else { return }
            let order = outlineView.sortDescriptors.compactMap { descriptor -> ScanRowComparator? in
                guard let column = Self.column(for: descriptor.key) else { return nil }
                return ScanRowComparator(column: column, order: descriptor.ascending ? .forward : .reverse)
            }
            onSort?(order)
        }

        private static func key(for column: ScanRowComparator.Column) -> String {
            switch column {
            case .path: "path"
            case .size: "size"
            case .language: "language"
            case .kind: "kind"
            }
        }
        private static func column(for key: String?) -> ScanRowComparator.Column? {
            switch key {
            case "path": .path
            case "size": .size
            case "language": .language
            case "kind": .kind
            default: nil
            }
        }
        private static func sizeDescription(_ state: SizeState) -> String {
            switch state {
            case .measuring: "Measuring…"
            case .growing(let bytes): "≥ \(ByteCountFormatter.string(fromByteCount: bytes, countStyle: .binary))"
            case .notMeasured: "—"
            case .measured(let bytes): ByteCountFormatter.string(fromByteCount: bytes, countStyle: .binary)
            case .partial(let bytes): bytes.map {
                "\(ByteCountFormatter.string(fromByteCount: $0, countStyle: .binary)) partial"
            } ?? "Partial · size unknown"
            }
        }
    }
}

private struct ArtifactReportCell: View {
    let text: String
    var language: ArtifactLanguage? = nil
    var usesMonospacedDigits = false
    var folderURL: URL? = nil
    var onReveal: () -> Void = {}
    @State private var isHovered = false

    var body: some View {
        HStack {
            if let language { ArtifactLanguageIcon(language: language) }
            if usesMonospacedDigits { Text(text).monospacedDigit() }
            else { Text(text) }
        }
            .frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
            .background(Color.accentColor.opacity(isHovered ? 0.16 : 0), in: .rect(cornerRadius: 4))
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .artifactFolderContextMenu(url: folderURL, onReveal: onReveal)
            .onTapGesture(count: 2) {
                guard folderURL != nil else { return }
                onReveal()
            }
    }
}

/// Shared bottom chrome keeps both scan and diagram windows aligned.
struct WindowStatusBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                content()
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 38, maxHeight: 38, alignment: .leading)
        }
    }
}

private struct ScanReportFooter: View {
    let profile: ScanProfileHistory
    let isScanning: Bool
    let warnings: [String]
    let showWarnings: () -> Void

    var body: some View {
        WindowStatusBar {
            // Keep the profile chart and warnings at the trailing edge.
            HStack(alignment: .center, spacing: 12) {
                Label {
                    Text("BuildHunter only reads files and folders. It never deletes artifacts.")
                        .nestedAccessibilityIdentifier("readOnlyStatus")
                } icon: {
                    Image(systemName: "eye.fill").accessibilityHidden(true)
                }
                Spacer(minLength: 0)
                HStack(spacing: 12) {
                    ScanProfileStatusItem(profile: profile, isScanning: isScanning)
                    if !warnings.isEmpty {
                        ScanWarningsStatusItem(warnings: warnings, showWarnings: showWarnings)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

/// How the status bar's warnings button presents warnings. Both stay available while the
/// two designs are compared; Settings > Experiments picks one.
enum ScanWarningsPresentation: String, CaseIterable, Identifiable {
    case window
    case popover

    static let storageKey = "scanWarningsPresentation"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .window: "Separate window"
        case .popover: "Popover"
        }
    }
}

private struct ScanWarningsStatusItem: View {
    let warnings: [String]
    let showWarnings: () -> Void
    @AppStorage(ScanWarningsPresentation.storageKey, store: SearchFilterSettings.defaultUserDefaults)
    private var presentation = ScanWarningsPresentation.window
    @Environment(\.accessibilityPrefix) private var prefix
    @State private var presented = false

    var body: some View {
        Button {
            switch presentation {
            case .window: showWarnings()
            case .popover: presented.toggle()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .accessibilityHidden(true)
                Text("\(warnings.count)")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .help("Review \(warnings.count) scan warnings")
        .accessibilityLabel("\(warnings.count) scan warnings")
        .nestedAccessibilityIdentifier("warnings")
        .popover(isPresented: $presented, arrowEdge: .top) {
            ScanWarningsPanel(warnings: warnings)
                .lineLimit(nil)
                .font(.body)
                .foregroundStyle(.primary)
                .padding(14)
                .frame(width: 440)
                .environment(\.accessibilityPrefix, prefix.isEmpty ? "warnings" : "\(prefix).warnings")
        }
    }
}

private struct ScanWarningsPanel: View {
    let warnings: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Scan warnings", systemImage: "exclamationmark.triangle.fill")
                .font(.headline)
                .foregroundStyle(.orange)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(warnings.enumerated()), id: \.offset) { _, warning in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(.orange)
                                .accessibilityHidden(true)
                            Text(warning)
                                .font(.callout)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .scrollIndicators(.visible)
            .frame(minHeight: 80, maxHeight: 320)
            .nestedAccessibilityIdentifier("list")
        }
    }
}

#Preview("Empty window") {
    BuildHunterWindow()
}

#Preview("Streaming results") {
    let model = WindowScanModel(source: PreviewIdleScanSource())
    model.acceptDemoTarget(named: "Sample project")
    model.apply(.discovered(generation: model.generation,
                             artifact: ScanArtifact(id: UUID(uuidString: "A0000000-0000-4000-8000-000000000002")!,
                                                    relativePath: "DemoFixture/App/.build",
                                                    language: "Swift", kind: .buildOutput)))
    return BuildHunterWindow(model: model)
}

#Preview("Stopped with unknown size") {
    let model = WindowScanModel(source: PreviewIdleScanSource())
    model.acceptDemoTarget(named: "Sample project")
    model.apply(.discovered(generation: model.generation,
                             artifact: ScanArtifact(id: UUID(uuidString: "A0000000-0000-4000-8000-000000000003")!,
                                                    relativePath: "DemoFixture/App/.build",
                                                    language: "Swift", kind: .buildOutput)))
    model.stop()
    return BuildHunterWindow(model: model)
}

#Preview("Incomplete with warning") {
    let model = WindowScanModel(source: PreviewIdleScanSource())
    model.acceptDemoTarget(named: "Sample project")
    model.apply(.warning(generation: model.generation, message: "Demo warning detail"))
    model.apply(.finished(generation: model.generation, result: .completed))
    return BuildHunterWindow(model: model)
}

private struct PreviewIdleScanSource: ScanEventSource {
    func events(for generation: UInt64, target: URL?) -> AsyncStream<ScanEvent> {
        AsyncStream { _ in }
    }

    func cancel(generation: UInt64) {}
}

/// Bundled assets keep badge rendering local and independent of filesystem scanning.
struct ArtifactLanguageIcon: View {
    let language: ArtifactLanguage

    var body: some View {
        Image(language.assetName)
            .renderingMode(language == .rust ? .template : .original)
            .resizable()
            .scaledToFit()
            .frame(width: 16, height: 16)
            .foregroundStyle(.primary)
            .help(language.rawValue)
            .accessibilityHidden(true)
    }
}

struct ArtifactLanguageBadges: View {
    let languages: Set<ArtifactLanguage>

    private var ordered: [ArtifactLanguage] {
        ArtifactLanguage.allCases.filter { languages.contains($0) }
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ordered, id: \.self) { language in
                ArtifactLanguageIcon(language: language)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Artifact languages")
        .accessibilityValue(ordered.map(\.rawValue).joined(separator: ", "))
    }
}
