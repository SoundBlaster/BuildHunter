import XCTest
import AppKit

@MainActor
final class BuildHunterUITests: XCTestCase {
    func testTemplateEditorValidatesAndKeepsInvalidDraft() {
        let app = launchWindow()
        defer { app.terminate() }
        openSettings(app)
        app.toolbars.buttons["Templates"].click()
        let new = app.buttons["buildhunter.templates.new"]
        XCTAssertTrue(new.waitForExistence(timeout: 5))
        new.click()
        let check = app.buttons["buildhunter.templates.check"]
        check.click()
        let status = app.staticTexts["buildhunter.templates.status"]
        let valid = NSPredicate(format: "value CONTAINS %@ OR label CONTAINS %@", "Valid catalog", "Valid catalog")
        expectation(for: valid, evaluatedWith: status)
        waitForExpectations(timeout: 10)
        let editor = app.textViews["buildhunter.templates.editor"]
        let editorViewport = app.scrollViews.containing(.textView, identifier: "buildhunter.templates.editor").firstMatch
        editorViewport.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25)).click()
        // Use the native action rather than a layout-dependent keyboard shortcut.
        app.menuBars.menuBarItems["Edit"].click()
        let selectAll = app.menuItems["Select All"]
        XCTAssertTrue(selectAll.isEnabled)
        selectAll.click()
        // Target the current responder: refocusing the large text-view element
        // can move the insertion point and discard the selection.
        app.typeText("{")
        XCTAssertEqual(editor.value as? String, "{", "The fixture must replace the entire JSON before validation")
        check.click()
        let invalid = NSPredicate(format: "NOT (value CONTAINS %@ OR label CONTAINS %@)", "Valid catalog", "Valid catalog")
        expectation(for: invalid, evaluatedWith: status)
        waitForExpectations(timeout: 10)
        XCTAssertEqual(editor.value as? String, "{")
        attachScreenshot(named: "templates-invalid-draft", from: app)
    }

    func testSettingsWindowPersistsSearchSelection() {
        let suite = "BuildHunter.SettingsUITests.\(UUID().uuidString)"
        var app = launchWindow(settingsSuite: suite)
        openSettings(app)
        let filterID = "buildhunter.settings.search.filter.swift.build"
        let swiftFilter = app.checkBoxes[filterID]
        XCTAssertTrue(swiftFilter.waitForExistence(timeout: 5), "The application menu must open the native Settings window")
        XCTAssertEqual((swiftFilter.value as? NSNumber)?.intValue, 1)
        swiftFilter.click()
        XCTAssertEqual((swiftFilter.value as? NSNumber)?.intValue, 0)
        attachScreenshot(named: "settings-search-exclusions", from: app)
        app.terminate()

        app = launchWindow(settingsSuite: suite)
        defer { app.terminate() }
        openSettings(app)
        let persisted = app.checkBoxes[filterID]
        XCTAssertTrue(persisted.waitForExistence(timeout: 5))
        XCTAssertEqual((persisted.value as? NSNumber)?.intValue, 0, "Search exclusions must persist across application launches")
        let enableAll = app.buttons["buildhunter.settings.search.enableAll"]
        XCTAssertTrue(enableAll.waitForExistence(timeout: 5))
        enableAll.click()
        XCTAssertEqual((persisted.value as? NSNumber)?.intValue, 1)
    }

    func testScanRulesFilterFindsDiskNameAndPreservesSelection() {
        let app = launchWindow(settingsSuite: "BuildHunter.SettingsUITests.\(UUID().uuidString)")
        defer { app.terminate() }
        openSettings(app)
        let search = app.textFields["buildhunter.settings.search.filterQuery"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.click()
        let clipboard = NSPasteboard.general
        let savedItems = (clipboard.pasteboardItems ?? []).map { item in
            let copy = NSPasteboardItem()
            for type in item.types {
                if let data = item.data(forType: type) { copy.setData(data, forType: type) }
            }
            return copy
        }
        clipboard.clearContents()
        clipboard.setString(".pytest_cache", forType: .string)
        app.menuBars.menuBarItems["Edit"].click()
        app.menuItems["Paste"].click()
        clipboard.clearContents()
        clipboard.writeObjects(savedItems)
        let rule = app.checkBoxes["buildhunter.settings.search.filter.python.pytest-cache"]
        XCTAssertTrue(rule.waitForExistence(timeout: 5))
        rule.click()
        XCTAssertEqual((rule.value as? NSNumber)?.intValue, 0)
        let python = app.checkBoxes["buildhunter.settings.search.group.Python"]
        let caches = app.checkBoxes["buildhunter.settings.search.group.Caches"]
        XCTAssertTrue(caches.waitForExistence(timeout: 5))
        XCTAssertEqual((python.value as? NSNumber)?.intValue, 2)
        XCTAssertEqual((caches.value as? NSNumber)?.intValue, 2)
        caches.click()
        XCTAssertEqual((rule.value as? NSNumber)?.intValue, 1)
        XCTAssertEqual((caches.value as? NSNumber)?.intValue, 1)
        caches.click()
        XCTAssertEqual((rule.value as? NSNumber)?.intValue, 0)
        XCTAssertEqual((caches.value as? NSNumber)?.intValue, 0)
    }

    func testScanProfileOpensFromStatusBar() {
        let app = launchWindow()
        defer { app.terminate() }
        let window = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 5))
        selectMockState("results", in: window, app: app)
        let chart = app.descendants(matching: .any)
            .matching(identifier: "buildhunter.report.profile.chart").firstMatch
        XCTAssertFalse(chart.exists, "The profile popover starts closed")
        let statusItem = app.buttons["buildhunter.report.profile"]
        XCTAssertTrue(statusItem.waitForExistence(timeout: 5))
        statusItem.click()
        XCTAssertTrue(chart.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["buildhunter.report.profile.average.label"].exists)
        XCTAssertTrue(app.staticTexts["buildhunter.report.profile.peak.label"].exists)
        attachScreenshot(named: "scan-profile-completed", from: app)
        app.radioButtons["Bytes/s"].click()
        let current = app.staticTexts["buildhunter.report.profile.current.value"]
        XCTAssertTrue(current.waitForExistence(timeout: 5))
        let idle = ByteCountFormatter.string(fromByteCount: 0, countStyle: .binary)
        expectValue(idle + "/s", of: current)
        attachScreenshot(named: "scan-profile-bytes", from: app)
        app.radioButtons["CPU"].click()
        expectValue("24%", of: current)
        attachScreenshot(named: "scan-profile-cpu", from: app)
        app.radioButtons["RAM"].click()
        let terminalRAM = ByteCountFormatter.string(fromByteCount: 104 * 1_048_576, countStyle: .binary)
        expectValue(terminalRAM, of: current)
        attachScreenshot(named: "scan-profile-ram", from: app)
        app.typeKey(.escape, modifierFlags: [])
        let closed = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"), object: chart)
        wait(for: [closed], timeout: 5)
    }

    func testWarningsTableCopiesRowsAndReopens() {
        let app = launchWindow()
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("incomplete", in: scanWindow, app: app)
        expectValue("Scan incomplete · review warnings", of: scanWindow.staticTexts["buildhunter.report.status"])
        let warnings = scanWindow.buttons["buildhunter.report.warnings"]
        XCTAssertTrue(warnings.waitForExistence(timeout: 5))
        warnings.click()
        let warningWindows = app.windows.containing(.any, identifier: "buildhunter.warnings.table")
        let window = warningWindows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 5))
        let row = window.outlines.firstMatch.outlineRows.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        let message = row.staticTexts.element(boundBy: 1)
        XCTAssertTrue(message.isHittable)
        message.click()
        app.typeKey("c", modifierFlags: .command)
        let expected = "Permission denied while reading Demo Workspace/Private/.build."
        XCTAssertEqual(NSPasteboard.general.string(forType: .string), expected)
        message.rightClick()
        let copy = window.menuItems["Copy"]
        XCTAssertTrue(copy.waitForExistence(timeout: 5))
        XCTAssertTrue(copy.isEnabled)
        let open = window.menuItems["Open in Finder"]
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        XCTAssertFalse(open.isEnabled, "Mock warnings have no actionable filesystem path")
        copy.click()
        XCTAssertEqual(NSPasteboard.general.string(forType: .string), expected)
        attachScreenshot(named: "warnings-table", from: app)
        app.typeKey("w", modifierFlags: .command)
        let closed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: window)
        wait(for: [closed], timeout: 5)
        XCTAssertTrue(scanWindow.exists)
        warnings.click()
        XCTAssertTrue(window.waitForExistence(timeout: 5))
        XCTAssertEqual(warningWindows.count, 1)
        app.typeKey(.escape, modifierFlags: [])
        let escaped = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: window)
        wait(for: [escaped], timeout: 5)
    }

    func testWarningsPopoverIsAvailableBehindTheSetting() {
        // The argument domain overrides the Settings choice for this launch only.
        let app = launchWindow(arguments: ["-\(warningsPresentationKey)", "popover"])
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("incomplete", in: scanWindow, app: app)
        let warnings = scanWindow.buttons["buildhunter.report.warnings"]
        XCTAssertTrue(warnings.waitForExistence(timeout: 5))
        warnings.click()
        let list = app.scrollViews["buildhunter.report.warnings.list"]
        XCTAssertTrue(list.waitForExistence(timeout: 5), "The popover should list the warnings")
        attachScreenshot(named: "warnings-popover", from: app)
        XCTAssertEqual(app.windows.containing(.any, identifier: "buildhunter.warnings.table").count, 0,
                       "The popover setting must not open the warnings window")
        app.typeKey(.escape, modifierFlags: [])
        let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: list)
        wait(for: [dismissed], timeout: 5)
    }

    /// `ScanWarningsPresentation.storageKey` in the app.
    private let warningsPresentationKey = "scanWarningsPresentation"

    private func openSettings(_ app: XCUIApplication) {
        app.activate()
        app.menuBars.menuBarItems["BuildHunter"].click()
        let menuItem = app.menuItems["Settings…"]
        XCTAssertTrue(menuItem.waitForExistence(timeout: 5))
        menuItem.click()
        // SwiftUI remembers the last Settings tab across launches.
        let search = app.toolbars.buttons["Scan Rules"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.click()
    }

    func testMockStatesAndCaptureScreenshots() throws {
        let app = launchWindow()
        defer { app.terminate() }

        XCTAssertTrue(app.buttons["buildhunter.empty.openFolder"].waitForExistence(timeout: 10))
        attachScreenshot(named: "01-empty", from: app)

        // Re-enter empty after a populated report to cover the reset transition.
        let scenarios = ["results", "empty", "scanning", "stopped", "incomplete"]

        for (index, scenario) in scenarios.enumerated() {
            let mockStateMenu = app.descendants(matching: .any)
                .matching(identifier: "buildhunter.toolbar.mockState").firstMatch
            XCTAssertTrue(mockStateMenu.waitForExistence(timeout: 5))
            mockStateMenu.click()

            let optionID = "buildhunter.toolbar.mockState.scenario.\(scenario)"
            let option = app.descendants(matching: .any).matching(identifier: optionID).firstMatch
            XCTAssertTrue(option.waitForExistence(timeout: 5), "Missing mock-state option: \(optionID)")
            option.click()

            if scenario == "empty" {
                let openFolder = app.buttons["buildhunter.empty.openFolder"]
                XCTAssertTrue(openFolder.waitForExistence(timeout: 5),
                              "The empty scenario should return to folder selection")
                let reportTarget = app.descendants(matching: .any)
                    .matching(identifier: "buildhunter.report.target").firstMatch
                XCTAssertFalse(reportTarget.exists, "The empty scenario should clear the report")
            } else {
                let actionTitle = scenario == "scanning" ? "Stop" : "Rescan"
                XCTAssertTrue(app.buttons[actionTitle].waitForExistence(timeout: 5),
                              "The \(scenario) scenario should expose the \(actionTitle) action")
                if scenario == "incomplete" {
                    let warnings = app.descendants(matching: .any)
                        .matching(identifier: "buildhunter.report.warnings").firstMatch
                    XCTAssertTrue(warnings.waitForExistence(timeout: 5),
                                  "The incomplete scenario should expose warning details")
                    warnings.click()
                    let warningTable = app.descendants(matching: .any)
                        .matching(identifier: "buildhunter.warnings.table").firstMatch
                    XCTAssertTrue(warningTable.waitForExistence(timeout: 5),
                                  "Warning details should open in a separate table window")
                    app.typeKey("w", modifierFlags: .command)
                }
            }
            attachScreenshot(named: String(format: "%02d-%@", index + 2, scenario), from: app)
        }
    }

    func testOpenFolderPresentsAndDismissesPicker() {
        let app = launchWindow()
        defer { app.terminate() }

        let openFolder = app.buttons["buildhunter.empty.openFolder"]
        XCTAssertTrue(openFolder.waitForExistence(timeout: 10))
        openFolder.click()

        let cancel = app.descendants(matching: .any)
            .matching(identifier: "CancelButton").firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), "Open Folder should present a folder picker")
        attachScreenshot(named: "folder-picker", from: app)
        cancel.click()

        XCTAssertTrue(openFolder.waitForExistence(timeout: 5), "Cancel should return to the empty window")
    }

    func testDiagramSharesReportAndReusesItsWindow() {
        let app = launchWindow()
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        XCTAssertTrue(scanWindow.waitForExistence(timeout: 5))
        selectMockState("results", in: scanWindow, app: app)
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()

        let diagram = app.windows.containing(.staticText, identifier: "buildhunter.diagram.target").firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 10))
        let count = diagram.staticTexts["buildhunter.diagram.count"]
        XCTAssertTrue(count.waitForExistence(timeout: 5))
        expectValue("3 artifacts", of: count)
        let status = diagram.staticTexts["buildhunter.diagram.status"]
        expectValue("Scan complete", of: status)
        XCTAssertTrue(diagram.descendants(matching: .any)
            .matching(identifier: "buildhunter.diagram.chart").firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "diagram-results", from: app)

        // The value-based WindowGroup must reuse this report's companion window.
        activateWindow(titled: "BuildHunter", in: app)
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()
        XCTAssertEqual(app.windows.count, 2)
        selectMockState("scanning", in: scanWindow, app: app)
        activateWindow(titled: "Demo Workspace — Artifact Diagram", in: app)
        expectValue("Scanning · live updates", of: status)
        let emptyStatus = diagram.staticTexts["buildhunter.diagram.emptyStatus"]
        XCTAssertTrue(emptyStatus.waitForExistence(timeout: 5))
        expectValue("Waiting for sizes", of: emptyStatus)
        attachScreenshot(named: "diagram-scanning", from: app)

        selectMockState("stopped", in: scanWindow, app: app)
        activateWindow(titled: "Demo Workspace — Artifact Diagram", in: app)
        expectValue("Scan stopped · partial results", of: status)
        XCTAssertTrue(diagram.descendants(matching: .any)
            .matching(identifier: "buildhunter.diagram.chart").firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "diagram-partial", from: app)

        selectMockState("scanning", in: scanWindow, app: app)
        activateWindow(titled: "Demo Workspace — Artifact Diagram", in: app)
        expectValue("Scanning · live updates", of: status)
        diagram.buttons[XCUIIdentifierCloseWindow].click()
        XCTAssertTrue(diagram.waitForNonExistence(timeout: 5))
        XCTAssertTrue(scanWindow.buttons["Stop"].exists,
                      "Closing the companion diagram must not stop its scan")
    }

    func testDiagramTopologyChangesDoNotCrash() {
        let app = launchWindow()
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("results", in: scanWindow, app: app)
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()
        let diagram = app.windows.containing(.staticText, identifier: "buildhunter.diagram.target").firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 10))
        for _ in 0..<3 {
            for scenario in ["scanning", "results", "stopped"] {
                selectMockState(scenario, in: scanWindow, app: app)
                activateWindow(titled: "Demo Workspace — Artifact Diagram", in: app)
                let contentID = scenario == "scanning" ? "buildhunter.diagram.emptyStatus" : "buildhunter.diagram.chart"
                XCTAssertTrue(diagram.descendants(matching: .any).matching(identifier: contentID)
                    .firstMatch.waitForExistence(timeout: 5))
                // Capturing forces the updated chart through its Canvas render pass.
                _ = diagram.screenshot()
                XCTAssertEqual(app.state, .runningForeground, "Streaming topology changes must not crash Charts")
            }
        }
        attachScreenshot(named: "diagram-topology-regression", from: app)
    }

    func testDiagramHoverPreviewAndCenterNavigation() {
        let app = launchWindow()
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("results", in: scanWindow, app: app)
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()
        let diagram = app.windows.containing(.staticText, identifier: "buildhunter.diagram.target").firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 10))
        let focus = diagram.staticTexts["buildhunter.diagram.focus"]
        expectValue("Demo Workspace", of: focus)
        let chart = diagram.descendants(matching: .any).matching(identifier: "buildhunter.diagram.chart").firstMatch
        XCTAssertTrue(chart.waitForExistence(timeout: 5))
        let center = diagram.buttons["buildhunter.diagram.chart.centerUp"]
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        // Anchor to the actual center overlay: the chart's accessibility bounds can
        // include only its marks, rather than the complete square plot frame.
        // The fixture's Packages sector occupies the right side of the inner ring.
        center.coordinate(withNormalizedOffset: CGVector(dx: 1.25, dy: 0.5)).hover()
        expectValue("Packages", of: focus)
        XCTAssertTrue(diagram.buttons["buildhunter.diagram.folders.folder.Packages/Core"].exists)
        attachScreenshot(named: "diagram-hover-preview", from: app)
        diagram.staticTexts["buildhunter.diagram.target"].hover()
        expectValue("Demo Workspace", of: focus)
        let packages = diagram.buttons["buildhunter.diagram.folders.folder.Packages"]
        XCTAssertTrue(packages.waitForExistence(timeout: 5))
        packages.hover()
        attachScreenshot(named: "diagram-folder-hover", from: app)
        packages.click()
        expectValue("Packages", of: focus)
        XCTAssertTrue(center.isEnabled)
        center.click()
        expectValue("Demo Workspace", of: focus)
        XCTAssertFalse(center.isEnabled)
        // Synthetic reports deliberately have no filesystem URL to copy.
        XCTAssertFalse(diagram.buttons["buildhunter.diagram.copyPath"].isEnabled)
        XCTAssertFalse(diagram.buttons["buildhunter.diagram.showInFinder"].isEnabled)

        center.coordinate(withNormalizedOffset: CGVector(dx: 1.25, dy: 0.5)).rightClick()
        let revealMockSector = app.menuItems["Show in Finder"]
        XCTAssertTrue(revealMockSector.waitForExistence(timeout: 5))
        XCTAssertFalse(revealMockSector.isEnabled)
        app.typeKey(.escape, modifierFlags: [])
    }

    func testDiagramBranchExpansionAndRepeatedDeepReturn() {
        let app = launchWindow()
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("results", in: scanWindow, app: app)
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()
        let diagram = app.windows.containing(.staticText, identifier: "buildhunter.diagram.target").firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 10))
        let focus = diagram.staticTexts["buildhunter.diagram.focus"]
        let center = diagram.buttons["buildhunter.diagram.chart.centerUp"]
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        let filter = diagram.textFields["buildhunter.diagram.filter"]
        XCTAssertTrue(filter.waitForExistence(timeout: 5))
        for _ in 0..<3 {
            waitForEnabled(filter)
            // Click the actual inner-ring sector to exercise the graph gesture,
            // then continue through the same navigation coordinator via the list.
            center.coordinate(withNormalizedOffset: CGVector(dx: 1.25, dy: 0.5)).click()
            expectValue("Packages", of: focus)
            for path in ["Packages/Core", "Packages/Core/.build"] {
                let folder = diagram.buttons["buildhunter.diagram.folders.folder.\(path)"]
                XCTAssertTrue(folder.waitForExistence(timeout: 5))
                waitForEnabled(folder)
                folder.click()
                expectValue(path, of: focus)
                _ = diagram.screenshot()
                XCTAssertEqual(app.state, .runningForeground)
            }
            for parent in ["Packages/Core", "Packages", "Demo Workspace"] {
                waitForEnabled(center)
                center.click()
                expectValue(parent, of: focus)
                _ = diagram.screenshot()
                XCTAssertEqual(app.state, .runningForeground, "Returning from a deep folder must not crash Charts")
            }
        }
        // All artifacts can return directly across several ancestor levels.
        for path in ["Packages", "Packages/Core"] {
            let folder = diagram.buttons["buildhunter.diagram.folders.folder.\(path)"]
            XCTAssertTrue(folder.waitForExistence(timeout: 5))
            waitForEnabled(folder)
            folder.click()
            expectValue(path, of: focus)
        }
        let showAll = diagram.buttons["buildhunter.diagram.showAll"]
        waitForEnabled(showAll)
        showAll.click()
        expectValue("Demo Workspace", of: focus)
        waitForEnabled(filter)
        XCTAssertEqual(app.state, .runningForeground)
        attachScreenshot(named: "diagram-branch-expansion-return", from: app)
    }

    /// Screener pilot: records a `.vtrace` of one descent and one return. CI uploads the
    /// trace so the animation frames can be inspected without a local Mac.
    func testDiagramNavigationRecordsScreenerTrace() {
        let app = launchWindow(environment: ["BUILDHUNTER_SCREENER": "1"])
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("results", in: scanWindow, app: app)
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()
        let diagram = app.windows.containing(.staticText, identifier: "buildhunter.diagram.target").firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 10))
        let focus = diagram.staticTexts["buildhunter.diagram.focus"]
        let center = diagram.buttons["buildhunter.diagram.chart.centerUp"]
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        center.coordinate(withNormalizedOffset: CGVector(dx: 1.25, dy: 0.5)).click()
        expectValue("Packages", of: focus)
        pause(seconds: 2) // the recorder keeps capturing after the transition ends
        waitForEnabled(center)
        center.click()
        expectValue("Demo Workspace", of: focus)
        pause(seconds: 2)
        XCTAssertEqual(app.state, .runningForeground)
    }

    private func pause(seconds: TimeInterval) {
        _ = XCTWaiter.wait(for: [XCTestExpectation(description: "pause")], timeout: seconds)
    }

    private func waitForEnabled(_ element: XCUIElement) {
        let enabled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "enabled == true"), object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [enabled], timeout: 5), .completed,
                       "Navigation controls must be re-enabled after branch expansion")
    }

    func testExportAsksToWaitWhileScanning() {
        let app = launchWindow()
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("scanning", in: scanWindow, app: app)
        let export = scanWindow.buttons["buildhunter.toolbar.export"]
        XCTAssertTrue(export.waitForExistence(timeout: 5))
        export.click()
        let notice = app.staticTexts["Scan in progress"]
        XCTAssertTrue(notice.waitForExistence(timeout: 5), "Exporting a running scan should ask to wait")
        XCTAssertFalse(app.popUpButtons["buildhunter.export.format"].exists, "No Save panel while scanning")
        // The Touch Bar mirrors the alert's OK button, so click the one in the sheet.
        app.sheets.buttons["OK"].click()
        let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: notice)
        wait(for: [dismissed], timeout: 5)
    }

    func testExportWritesTheChosenFormatAndOrder() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("BuildHunter Export \(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let app = launchWindow(environment: ["BUILDHUNTER_EXPORT_DIRECTORY": directory.path])
        defer { app.terminate() }
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("results", in: scanWindow, app: app)

        app.menuBars.menuBarItems["File"].click()
        let command = app.menuItems["Export Results…"]
        XCTAssertTrue(command.waitForExistence(timeout: 5))
        command.click()
        let format = app.popUpButtons["buildhunter.export.format"]
        let order = app.popUpButtons["buildhunter.export.order"]
        XCTAssertTrue(format.waitForExistence(timeout: 5), "The Save panel should offer a format choice")
        XCTAssertTrue(order.exists, "The Save panel should offer a row order choice")
        format.click()
        app.menuItems["JSON"].click()
        order.click()
        app.menuItems["Largest first"].click()
        attachScreenshot(named: "export-panel", from: app)
        let save = app.descendants(matching: .any).matching(identifier: "OKButton").firstMatch
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        save.click()

        func exported() -> [URL] {
            ((try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? [])
                .filter { $0.pathExtension == "json" }
        }
        let written = expectation(for: NSPredicate { _, _ in !exported().isEmpty }, evaluatedWith: nil)
        wait(for: [written], timeout: 10)
        let file = try XCTUnwrap(exported().first)
        XCTAssertTrue(file.lastPathComponent.hasPrefix("BuildHunter-Demo Workspace-"))
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        XCTAssertEqual(object["status"] as? String, "complete")
        XCTAssertEqual(object["root"] as? String, "Demo Workspace")
        let artifacts = try XCTUnwrap(object["artifacts"] as? [[String: Any]])
        // Largest first differs from the table's path order (Services sorts before Tools).
        XCTAssertEqual(artifacts.compactMap { $0["relative_path"] as? String },
                       ["Packages/Core/.build", "Tools/Indexer/target", "Services/API/.pytest_cache"])
        XCTAssertEqual(artifacts.first?["language"] as? String, "swift")
    }

    func testTableHeadersSortRowsInBothDirections() {
        let app = launchWindow()
        defer { app.terminate() }
        let window = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        selectMockState("results", in: window, app: app)
        // SwiftUI Table exposes an AXOutline on macOS. Read the Path cell
        // within its first row rather than relying on a combined row label.
        let table = window.outlines.firstMatch
        XCTAssertTrue(table.waitForExistence(timeout: 5))
        let firstRow = table.outlineRows.element(boundBy: 0)
        expectRowPath("Packages/Core/.build", of: firstRow)
        rightClickPath("Packages/Core/.build", in: firstRow)
        let revealMockRow = app.menuItems["Show in Finder"]
        XCTAssertTrue(revealMockRow.waitForExistence(timeout: 5))
        XCTAssertFalse(revealMockRow.isEnabled, "Mock rows do not refer to real filesystem folders")
        app.typeKey(.escape, modifierFlags: [])
        let pathHeader = table.buttons["Path"]
        XCTAssertTrue(pathHeader.waitForExistence(timeout: 5))
        clickTableHeader(pathHeader)
        expectRowPath("Tools/Indexer/target", of: firstRow)
        clickTableHeader(pathHeader)
        expectRowPath("Packages/Core/.build", of: firstRow)
        clickTableHeader(table.buttons["Size"])
        expectRowPath("Services/API/.pytest_cache", of: firstRow)
        clickTableHeader(table.buttons["Size"])
        expectRowPath("Packages/Core/.build", of: firstRow)
        clickTableHeader(table.buttons["Language"])
        expectRowPath("Services/API/.pytest_cache", of: firstRow)
        // AXOutlineRow is a structural container: XCTest can report it as not
        // hittable even after its Path cell is visible and sorting has passed.
        let pathText = firstRow.staticTexts.matching(
            NSPredicate(format: "value == %@ OR label == %@",
                        "Services/API/.pytest_cache", "Services/API/.pytest_cache")
        ).firstMatch
        XCTAssertTrue(pathText.waitForExistence(timeout: 5))
        pathText.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).hover()
        attachScreenshot(named: "report-sorted-columns-and-footer", from: app)
    }

    func testFullFolderPathCanBeCopiedAfterOpeningARealTarget() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("BuildHunter UI \(UUID().uuidString)", isDirectory: true)
        let cache = root.appendingPathComponent("Package/.build", isDirectory: true)
        try FileManager.default.createDirectory(at: cache, withIntermediateDirectories: true)
        try Data(repeating: 65, count: 4_096).write(to: cache.appendingPathComponent("fixture.o"))
        defer { try? FileManager.default.removeItem(at: root) }
        // realpath can resolve /var -> /private/var only after the fixture exists.
        let selectedRoot = root.resolvingSymlinksInPath()
        let app = launchWindow()
        defer { app.terminate() }
        // Remove restored companion windows before opening a modal chooser. Merely
        // raising its owner does not keep a diagram from intercepting later input.
        for diagram in app.windows.matching(NSPredicate(format: "identifier BEGINSWITH %@", "artifact-diagram-")).allElementsBoundByIndex {
            diagram.buttons[XCUIIdentifierCloseWindow].click()
        }
        activateWindow(titled: "BuildHunter", in: app)
        let emptyWindow = app.windows.containing(.button, identifier: "buildhunter.empty.openFolder").firstMatch
        emptyWindow.buttons["buildhunter.empty.openFolder"].click()
        let open = app.descendants(matching: .any).matching(identifier: "OKButton").firstMatch
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        app.typeKey("g", modifierFlags: [.command, .shift])
        let path = app.textFields["PathTextField"]
        XCTAssertTrue(path.waitForExistence(timeout: 5), "Go to Folder must own keyboard input before entering the fixture path")
        path.click()
        path.typeKey("a", modifierFlags: .command)
        path.typeText(selectedRoot.path)
        XCTAssertEqual(path.value as? String, selectedRoot.path)
        path.typeKey(.return, modifierFlags: [])
        open.click()
        let scanWindow = app.windows.containing(.button, identifier: "buildhunter.toolbar.openDiagram").firstMatch
        expectValue("Scan complete", of: scanWindow.staticTexts["buildhunter.report.status"])
        let resultRow = scanWindow.outlines.firstMatch.outlineRows.element(boundBy: 0)
        rightClickPath("Package/.build", in: resultRow)
        let revealRealRow = app.menuItems["Show in Finder"]
        XCTAssertTrue(revealRealRow.waitForExistence(timeout: 5))
        XCTAssertTrue(revealRealRow.isEnabled, "A real scan row must expose its folder in Finder")
        app.typeKey(.escape, modifierFlags: [])
        scanWindow.buttons["buildhunter.toolbar.openDiagram"].click()
        let diagram = app.windows.containing(.staticText, identifier: "buildhunter.diagram.target").firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 10))
        let focus = diagram.staticTexts["buildhunter.diagram.focus"]
        expectFilesystemPath(selectedRoot.path, of: focus)
        let revealPath = diagram.buttons["buildhunter.diagram.showInFinder"]
        XCTAssertTrue(revealPath.waitForExistence(timeout: 5))
        XCTAssertTrue(revealPath.isEnabled)
        XCTAssertTrue(revealPath.isHittable, "The Finder action must render a clickable icon for a long path")
        revealPath.rightClick()
        let revealHeader = app.menuItems["Show in Finder"]
        XCTAssertTrue(revealHeader.waitForExistence(timeout: 5))
        XCTAssertTrue(revealHeader.isEnabled, "The path header must offer Finder for a real target")
        app.typeKey(.escape, modifierFlags: [])
        // Entering a folder by its sector leaves the pointer at rest over the new layout, where
        // hover stays suppressed until it moves. The sector under it must still offer Finder.
        let center = diagram.buttons["buildhunter.diagram.chart.centerUp"]
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        let sectorPoint = center.coordinate(withNormalizedOffset: CGVector(dx: 1.25, dy: 0.5))
        sectorPoint.click()
        expectFilesystemPath(selectedRoot.appendingPathComponent("Package").path, of: focus)
        sectorPoint.rightClick()
        let revealRestingSector = app.menuItems["Show in Finder"]
        XCTAssertTrue(revealRestingSector.waitForExistence(timeout: 5))
        XCTAssertTrue(revealRestingSector.isEnabled, "The sector under a resting pointer must offer Finder")
        app.typeKey(.escape, modifierFlags: [])
        waitForEnabled(center)
        center.click()
        expectFilesystemPath(selectedRoot.path, of: focus)
        let packageRow = diagram.buttons["buildhunter.diagram.folders.folder.Package"]
        packageRow.rightClick()
        let revealRealFolder = app.menuItems["Show in Finder"]
        XCTAssertTrue(revealRealFolder.waitForExistence(timeout: 5))
        XCTAssertTrue(revealRealFolder.isEnabled)
        app.typeKey(.escape, modifierFlags: [])
        packageRow.click()
        expectFilesystemPath(selectedRoot.appendingPathComponent("Package").path, of: focus)
        waitForEnabled(diagram.buttons["buildhunter.diagram.copyPath"])
        // Copy must preserve exactly the absolute path shown by the app.
        let expected = try XCTUnwrap(focus.value as? String)
        diagram.buttons["buildhunter.diagram.copyPath"].click()
        let filter = diagram.textFields["buildhunter.diagram.filter"]
        filter.click()
        app.typeKey("v", modifierFlags: .command)
        XCTAssertEqual(filter.value as? String, expected)
        attachScreenshot(named: "diagram-full-path-copy", from: app)
    }

    private func selectMockState(_ state: String, in window: XCUIElement, app: XCUIApplication) {
        activateWindow(titled: "BuildHunter", in: app)
        let menu = window.descendants(matching: .any)
            .matching(identifier: "buildhunter.toolbar.mockState").firstMatch
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        menu.click()
        let option = app.descendants(matching: .any)
            .matching(identifier: "buildhunter.toolbar.mockState.scenario.\(state)").firstMatch
        XCTAssertTrue(option.waitForExistence(timeout: 5))
        option.click()
    }

    private func activateWindow(titled title: String, in app: XCUIApplication) {
        // The companion window can cover the toolbar. Select the owner via the
        // native Window menu before interacting with its controls.
        let windowMenu = app.menuBars.menuBarItems["Window"]
        windowMenu.click()
        let item = windowMenu.menuItems[title]
        XCTAssertTrue(item.waitForExistence(timeout: 5))
        item.click()
    }

    private func expectValue(_ text: String, of element: XCUIElement,
                             file: StaticString = #filePath, line: UInt = #line) {
        // SwiftUI Text exposes its content as AXValue on macOS, not AXTitle/label.
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", text),
                                                    object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed,
                       "Expected static text value: \(text)", file: file, line: line)
    }

    private func clickTableHeader(_ header: XCUIElement) {
        // SwiftUI Table's AX button can be marked not hittable on macOS 26
        // even while visibly laid out. Clicking its center avoids XCTest's
        // incorrect automatic ScrollView repositioning of the header.
        XCTAssertTrue(header.waitForExistence(timeout: 5))
        header.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).click()
    }

    private func rightClickPath(_ path: String, in row: XCUIElement) {
        // Target the rendered Path text, not the enclosing AX cell's center.
        let text = row.staticTexts.matching(
            NSPredicate(format: "value == %@ OR label == %@", path, path)
        ).firstMatch
        XCTAssertTrue(text.waitForExistence(timeout: 5), "The Path text must exist before opening its menu")
        text.rightClick()
    }

    private func expectRowPath(_ path: String, of row: XCUIElement,
                               file: StaticString = #filePath, line: UInt = #line) {
        let cell = row.descendants(matching: .any).matching(
            NSPredicate(format: "value == %@ OR label BEGINSWITH %@", path, path)
        ).firstMatch
        XCTAssertTrue(cell.waitForExistence(timeout: 5),
                      "Expected first row Path cell: \(path); got \(row.debugDescription)", file: file, line: line)
    }

    private func expectFilesystemPath(_ path: String, of element: XCUIElement,
                                      file: StaticString = #filePath, line: UInt = #line) {
        // NSOpenPanel may return either spelling of macOS's /var symlink.
        // Both are absolute paths to the same fixture; compare the text shown
        // exactly when checking the Copy action below.
        let alternate = path.hasPrefix("/private/var/")
            ? String(path.dropFirst("/private".count))
            : (path.hasPrefix("/var/") ? "/private" + path : path)
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@ OR value == %@", path, alternate), object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed,
                       "Expected absolute fixture path: \(path); got \(element.value ?? "nil")", file: file, line: line)
    }

    private func launchWindow(settingsSuite: String = "BuildHunter.UITests.\(UUID().uuidString)",
                              environment: [String: String] = [:],
                              arguments: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += arguments
        app.launchEnvironment["BUILDHUNTER_SETTINGS_SUITE"] = settingsSuite
        app.launchEnvironment.merge(environment) { _, new in new }
        // Register cleanup before asserting, so a failed launch cannot leave
        // a windowless process behind for the next test.
        addTeardownBlock { app.terminate() }
        app.launch()
        app.activate()

        // Relaunch can leave a macOS multiwindow app running without a window.
        // Invoke the actual menu command: a keyboard shortcut can be consumed
        // by another app or a global shortcut on the developer's desktop.
        if !app.windows.firstMatch.waitForExistence(timeout: 5) {
            app.menuBars.menuBarItems["File"].click()
            let newWindow = app.menuItems["New BuildHunter Window"]
            XCTAssertTrue(newWindow.waitForExistence(timeout: 5))
            newWindow.click()
        }
        let hasWindow = app.windows.firstMatch.waitForExistence(timeout: 5)
        if !hasWindow {
            attachScreenshot(named: "launch-missing-window", from: app)
            let hierarchy = XCTAttachment(string: app.debugDescription)
            hierarchy.name = "launch-accessibility-hierarchy"
            hierarchy.lifetime = .keepAlways
            add(hierarchy)
        }
        XCTAssertTrue(hasWindow,
                      "A BuildHunter window must exist before testing its controls; app state: \(app.state)")
        return app
    }

    private func attachScreenshot(named name: String, from app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
