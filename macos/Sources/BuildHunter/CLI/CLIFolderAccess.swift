import AppKit
import Foundation

/// Keeps the CLI's sandbox extensions alive for the entire synchronous Rust run.
@MainActor
enum CLIFolderAccess {
    struct Request: Equatable {
        let folder: URL
        var writable: Bool
    }

    enum Plan: Equatable {
        case direct
        case invalid(String)
        case folders([Request])
    }

    private static let bookmarkPrefix = "cli.folder-bookmark.v1."

    /// The Rust parser remains authoritative. Invalid or non-scanning commands
    /// go straight to Rust so that they do not trigger a filesystem dialog.
    static func plan(arguments: [String]) -> Plan {
        var root: String?
        var outputs: [String] = []
        var index = 0
        while index < arguments.count {
            let arg = arguments[index]
            switch arg {
            case "--help", "-h", "--list-filters":
                return .direct
            case "--json", "--apparent", "--include-envs", "--git":
                break
            case "--exclude", "--language", "--profile", "--profile-rules":
                index += 1
                guard index < arguments.count, !arguments[index].isEmpty,
                      !arguments[index].hasPrefix("-") else { return .direct }
                if arg == "--profile" || arg == "--profile-rules" {
                    outputs.append(arguments[index])
                }
            default:
                if arg.hasPrefix("--exclude=") { break }
                guard !arg.hasPrefix("-"), root == nil else { return .direct }
                root = arg
            }
            index += 1
        }
        guard let root, root.hasPrefix("/") else {
            return .invalid("BuildHunter: sandboxed CLI requires an absolute scan path. Use \"$PWD\" for the current directory.")
        }
        guard outputs.allSatisfy({ $0.hasPrefix("/") }) else {
            return .invalid("BuildHunter: sandboxed CLI requires absolute profile output paths.")
        }
        let target = URL(fileURLWithPath: root).standardizedFileURL
        var requests = [Request(folder: target, writable: false)]
        for output in outputs {
            let folder = URL(fileURLWithPath: output).standardizedFileURL.deletingLastPathComponent()
            if contains(requests[0].folder, folder) {
                requests[0].writable = true
            } else if !requests.contains(where: { $0.folder.path == folder.path && $0.writable }) {
                requests.append(Request(folder: folder, writable: true))
            }
        }
        return .folders(requests)
    }

    static func contains(_ parent: URL, _ child: URL) -> Bool {
        let parentPath = parent.standardizedFileURL.path
        let childPath = child.standardizedFileURL.path
        return childPath == parentPath || childPath.hasPrefix(parentPath == "/" ? "/" : parentPath + "/")
    }

    static func run(arguments: [String], body: () -> Void) -> Bool {
        let requests: [Request]
        switch plan(arguments: arguments) {
        case .direct:
            body()
            return true
        case .invalid(let message):
            fputs(message + "\n", stderr)
            return false
        case .folders(let folders):
            requests = folders
        }
        var scopes: [URL] = []
        defer { scopes.reversed().forEach { $0.stopAccessingSecurityScopedResource() } }
        for request in requests {
            guard let scope = access(request) else { return false }
            scopes.append(scope)
        }
        body()
        return true
    }

    private static func access(_ request: Request) -> URL? {
        let defaults = UserDefaults.standard
        for (key, value) in defaults.dictionaryRepresentation() where key.hasPrefix(bookmarkPrefix) {
            guard let entry = value as? [String: Any], let data = entry["data"] as? Data,
                  let writable = entry["writable"] as? Bool, !request.writable || writable else { continue }
            var stale = false
            guard let url = try? URL(resolvingBookmarkData: data,
                options: [.withSecurityScope, .withoutUI, .withoutMounting],
                relativeTo: nil, bookmarkDataIsStale: &stale),
                  contains(url, request.folder), url.startAccessingSecurityScopedResource() else { continue }
            if stale, let renewed = try? bookmark(for: url, writable: writable) {
                defaults.set(["data": renewed, "writable": writable], forKey: key)
            }
            return url
        }
        return choose(request, defaults: defaults)
    }

    private static func choose(_ request: Request, defaults: UserDefaults) -> URL? {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.directoryURL = request.folder
        panel.prompt = "Allow Access"
        panel.message = request.writable
            ? "Choose this folder or a parent folder to save the requested profile: \(request.folder.path)"
            : "Choose this folder or a parent folder to scan: \(request.folder.path)"
        guard panel.runModal() == .OK, let selected = panel.url,
              selected.startAccessingSecurityScopedResource() else {
            fputs("BuildHunter: folder access was not granted.\n", stderr)
            return nil
        }
        guard contains(selected, request.folder) else {
            selected.stopAccessingSecurityScopedResource()
            fputs("BuildHunter: the selected folder does not contain the requested path.\n", stderr)
            return nil
        }
        let data: Data
        do {
            data = try bookmark(for: selected, writable: request.writable)
        } catch {
            selected.stopAccessingSecurityScopedResource()
            fputs("BuildHunter: could not save folder access: \(error.localizedDescription)\n", stderr)
            return nil
        }
        // The app's file-picker entitlement permits writes. Replace the
        // picker's scope with the bookmark's read-only scope for normal scans.
        selected.stopAccessingSecurityScopedResource()
        do {
            var stale = false
            let scoped = try URL(resolvingBookmarkData: data,
                options: [.withSecurityScope, .withoutUI, .withoutMounting],
                relativeTo: nil, bookmarkDataIsStale: &stale)
            guard contains(scoped, request.folder), scoped.startAccessingSecurityScopedResource() else {
                fputs("BuildHunter: could not activate folder access.\n", stderr)
                return nil
            }
            let key = bookmarkPrefix + Data(scoped.standardizedFileURL.path.utf8).base64EncodedString()
                + (request.writable ? ".write" : ".read")
            defaults.set(["data": data, "writable": request.writable], forKey: key)
            // A CLI process may exit immediately after a small scan.
            guard defaults.synchronize() else {
                scoped.stopAccessingSecurityScopedResource()
                fputs("BuildHunter: could not persist folder access.\n", stderr)
                return nil
            }
            return scoped
        } catch {
            fputs("BuildHunter: could not save folder access: \(error.localizedDescription)\n", stderr)
            return nil
        }
    }

    private static func bookmark(for url: URL, writable: Bool) throws -> Data {
        var options: URL.BookmarkCreationOptions = [.withSecurityScope]
        if !writable { options.insert(.securityScopeAllowOnlyReadAccess) }
        return try url.bookmarkData(options: options, includingResourceValuesForKeys: nil, relativeTo: nil)
    }
}
