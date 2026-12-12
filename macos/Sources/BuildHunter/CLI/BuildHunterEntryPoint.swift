import AppKit
import Foundation

@main
enum BuildHunterEntryPoint {
    @MainActor
    static func main() {
        guard CommandLine.arguments.dropFirst().first == "--cli" else {
            BuildHunterApp.main()
            return
        }
        if bh_cli_needs_folder_access() == 0 {
            bh_cli_run()
            return
        }
        let result = CLIFolderAccess.run(arguments: Array(CommandLine.arguments.dropFirst(2))) {
            bh_cli_run()
        }
        if !result { exit(2) }
    }
}
