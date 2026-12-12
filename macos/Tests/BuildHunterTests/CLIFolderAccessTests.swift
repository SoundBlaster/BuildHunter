import Foundation
import Testing
@testable import BuildHunter

@Suite("CLI sandbox access")
@MainActor
struct CLIFolderAccessTests {
    private let cwd = URL(fileURLWithPath: "/Users/example/Projects", isDirectory: true)

    @Test("Scanning selects its root and does not request write access")
    func readOnlyRoot() {
        #expect(CLIFolderAccess.plan(arguments: ["App", "--json"], workingDirectory: cwd) ==
            .folders([.init(folder: cwd.appendingPathComponent("App"), writable: false)]))
    }

    @Test("Profile output inside a scan requests one writable scope")
    func profileInsideRoot() {
        #expect(CLIFolderAccess.plan(arguments: ["App", "--profile", "App/profile.json"], workingDirectory: cwd) ==
            .folders([.init(folder: cwd.appendingPathComponent("App"), writable: true)]))
    }

    @Test("An external profile output needs its own writable folder")
    func profileOutsideRoot() {
        #expect(CLIFolderAccess.plan(arguments: ["App", "--profile-rules", "../metrics/result.json"], workingDirectory: cwd) ==
            .folders([.init(folder: cwd.appendingPathComponent("App"), writable: false),
                      .init(folder: URL(fileURLWithPath: "/Users/example/metrics", isDirectory: true), writable: true)]))
    }

    @Test("Help and invalid commands do not ask for access")
    func commandsWithoutScan() {
        for args in [["--help"], ["--list-filters", "--json"], ["--profile"], ["--unknown"], ["a", "b"]] {
            #expect(CLIFolderAccess.plan(arguments: args, workingDirectory: cwd) == .direct)
        }
    }

    @Test("Directory containment respects path components")
    func componentBoundaries() {
        let base = cwd.appendingPathComponent("App")
        #expect(CLIFolderAccess.contains(base, base.appendingPathComponent("nested")))
        #expect(!CLIFolderAccess.contains(base, cwd.appendingPathComponent("Application")))
        #expect(CLIFolderAccess.contains(URL(fileURLWithPath: "/"), base))
    }
}
