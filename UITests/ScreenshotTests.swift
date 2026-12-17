import XCTest

final class ScreenshotTests: BaseTestCase {
    override var additionalLaunchArguments: [String] {
        name.contains("testWalkthrough") ? ["--uitesting-show-onboarding"] : []
    }

    override func prepareTestWorkspace() {
        let support = UITestAppSupport.directory
        try? Data("{\"isEnabled\":true,\"branchName\":\"ui-root\"}".utf8)
            .write(to: support.appending(path: "default-branch.json"))
        try? Data("\"head\"".utf8)
            .write(to: support.appending(path: "worktree-base-ref.json"))
    }

    func testWalkthrough() throws {
        do {
            let setupButton = app.buttons["onboarding-setup-button"]
            waitFor(setupButton)
            screenshot("onboarding-welcome")
            setupButton.click()

            let shellPicker = app.popUpButtons["onboarding-shell-picker"]
            waitFor(shellPicker)
            screenshot("onboarding-shell")
            app.buttons["onboarding-shell-continue-button"].click()
            waitForDisappear(shellPicker, timeout: 10)

            let doneButton = app.buttons["onboarding-done-button"]
            waitFor(doneButton, timeout: 10)
            let enabled = expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: doneButton)
            wait(for: [enabled], timeout: 15)
            screenshot("onboarding-tools")
            doneButton.click()

            let onboardingSheet = app.sheets.firstMatch
            waitFor(onboardingSheet)
            waitFor(app.buttons["onboarding-statusline-skip-button"], timeout: 10)
            waitFor(
                app.descendants(matching: .any)
                    .matching(identifier: "settings-statusline-percentages-text-toggle").firstMatch
            )
            XCTAssertGreaterThan(onboardingSheet.frame.width, 520)
            XCTAssertGreaterThan(onboardingSheet.frame.height, 360)
            screenshot("onboarding-status-line")

            let statusLineSaveButton = app.buttons["onboarding-statusline-save-button"]
            let statusLineHittable = expectation(
                for: NSPredicate(format: "hittable == true"),
                evaluatedWith: statusLineSaveButton
            )
            wait(for: [statusLineHittable], timeout: 5)
            statusLineSaveButton.click()

            let cliFlagsSaveButton = app.buttons["onboarding-cliflags-save-button"]
            waitFor(cliFlagsSaveButton)
            let cliFlagsHittable = expectation(
                for: NSPredicate(format: "hittable == true"),
                evaluatedWith: cliFlagsSaveButton
            )
            wait(for: [cliFlagsHittable], timeout: 5)
            waitFor(
                app.descendants(matching: .any)
                    .matching(identifier: "settings-cli-option-show---continue").firstMatch
            )
            screenshot("onboarding-cli-flags")
            cliFlagsSaveButton.click()

            let finishButton = app.buttons["onboarding-profiles-finish-button"]
            waitFor(finishButton)
            waitFor(app.descendants(matching: .any).matching(identifier: "profile-new-button").firstMatch)
            screenshot("onboarding-profiles")
            finishButton.click()
        }

        waitFor(emptyStateHint)
        screenshot("empty-state")

        app.typeKey("t", modifierFlags: .command)
        waitFor(app.textFields["new-tab-name-field"])
        screenshot("new-tab-sheet")
        app.textFields["new-tab-name-field"].typeText("Alpha")
        let baseBranchField = app.textFields["new-tab-base-branch-field"]
        waitFor(baseBranchField)
        baseBranchField.click()
        baseBranchField.typeText("ui-root")
        app.buttons["new-tab-choose-dir-button"].click()
        let createTabButton = app.buttons["new-tab-create-button"]
        waitFor(createTabButton)
        screenshot("new-tab-sheet-filled")
        app.buttons["new-tab-cancel-button"].click()
        waitForDisappear(app.textFields["new-tab-name-field"])
        createTab(named: "Alpha")
        waitFor(app.buttons["tab-button-Alpha"].firstMatch)
        screenshot("main-window-tab")

        app.typeKey("p", modifierFlags: .command)
        let existingWorktreeField = app.textFields["new-pane-name-field"]
        waitFor(existingWorktreeField)
        existingWorktreeField.click()
        existingWorktreeField.typeText("ui-root")
        app.buttons["new-pane-open-button"].click()

        let takeoverCancel = app.buttons["Cancel"].firstMatch
        waitFor(takeoverCancel, timeout: 25)
        screenshot("existing-worktree-prompt")
        app.buttons["Don't Manage"].firstMatch.click()
        let primaryPane = app.staticTexts["pane-name-UITestWorkspace"].firstMatch
        waitFor(primaryPane, timeout: 25)
        let cancelledPaneClose = app.descendants(matching: .any)
            .matching(identifier: "pane-close-UITestWorkspace").firstMatch
        waitFor(cancelledPaneClose, timeout: 10)
        cancelledPaneClose.click()
        waitForDisappear(primaryPane, timeout: 10)

        app.typeKey("p", modifierFlags: .command)
        let newPaneField = app.textFields["new-pane-name-field"]
        waitFor(newPaneField)
        screenshot("new-pane-sheet")
        XCTAssertFalse(app.checkBoxes["new-pane-agent-control-toggle"].exists)
        app.buttons["new-pane-more-settings-button"].click()
        waitFor(app.checkBoxes["new-pane-agent-control-toggle"])
        screenshot("new-pane-agent-control")
        app.buttons["new-pane-advanced-settings-done-button"].click()
        app.buttons["new-pane-cli-options-button"].click()
        waitFor(app.buttons["new-pane-cli-options-done-button"])
        screenshot("new-pane-cli-options")
        app.buttons["new-pane-cli-options-done-button"].click()
        app.typeKey(.escape, modifierFlags: [])
        waitForDisappear(newPaneField, timeout: 25)
        createPane(named: "feature-a")
        createPane(named: "feature-b")
        screenshot("split-panes")
        let featureAHeader = app.descendants(matching: .any)
            .matching(identifier: "pane-header-feature-a").firstMatch
        waitFor(featureAHeader)
        featureAHeader.click()
        screenshot("split-panes-first-active")
        featureAHeader.rightClick()
        let scrollbackMenu = app.windows.firstMatch.menuItems["Scrollback History"]
        waitFor(scrollbackMenu)
        scrollbackMenu.hover()
        waitFor(app.menuItems["Unlimited (50,000-line cap)"])
        screenshot("pane-scrollback-menu")
        app.typeKey(.escape, modifierFlags: [])
        app.typeKey(.escape, modifierFlags: [])

        GitUITestWorkspace.addManagedSecondaryWorktree(
            folder: "wt-cleanup",
            newTrackingBranch: "track-wt-cleanup"
        )
        createPane(named: "wt-cleanup")
        app.descendants(matching: .any)
            .matching(identifier: "pane-close-wt-cleanup").firstMatch.click()
        let keepWorktree = app.buttons["Keep Worktree"].firstMatch
        waitFor(keepWorktree, timeout: 10)
        screenshot("worktree-cleanup-alert")
        app.windows.firstMatch.buttons["Cancel"].firstMatch.click()
        waitForDisappear(keepWorktree)

        createTab(named: "Beta")
        let alphaTab = app.buttons["tab-button-Alpha"].firstMatch
        let betaTab = app.buttons["tab-button-Beta"].firstMatch
        waitFor(alphaTab)
        waitFor(betaTab)
        alphaTab.click(forDuration: 0.5, thenDragTo: betaTab)
        XCTAssertLessThan(betaTab.frame.minX, alphaTab.frame.minX)

        alphaTab.click()
        let firstPane = app.staticTexts["pane-name-feature-a"].firstMatch
        let secondPane = app.staticTexts["pane-name-feature-b"].firstMatch
        waitFor(firstPane)
        waitFor(secondPane)
        firstPane.click(forDuration: 0.5, thenDragTo: secondPane)
        XCTAssertLessThan(secondPane.frame.minX, firstPane.frame.minX)
        screenshot("reordered-tabs-and-panes")

        do {
            app.typeKey(",", modifierFlags: .command)
            let settingsWindow = app.windows["AgentSessionManager Settings"]
            waitFor(settingsWindow)
            XCTAssertEqual(round(settingsWindow.frame.width), 900)
            XCTAssertEqual(round(settingsWindow.frame.height), 584)

            let panesTab = app.descendants(matching: .any).matching(identifier: "settings-sidebar-panes").firstMatch
            waitFor(panesTab)
            panesTab.click()
            screenshot("settings-panes")

            let injectionPolicyPicker = settingsWindow.descendants(matching: .any)
                .matching(identifier: "settings-agent-control-injection-policy-picker").firstMatch
            waitFor(injectionPolicyPicker)
            screenshot("settings-agent-control")

            let notificationsTab = app.descendants(matching: .any).matching(
                identifier: "settings-sidebar-notifications"
            )
            .firstMatch
            waitFor(notificationsTab)
            notificationsTab.click()
            screenshot("settings-notifications")

            let profilesTab = app.descendants(matching: .any).matching(identifier: "settings-sidebar-profiles")
                .firstMatch
            waitFor(profilesTab)
            profilesTab.click()
            let newProfileButton = app.buttons["New Profile"]
            waitFor(newProfileButton)
            newProfileButton.click()
            let profileNameField = app.textFields["profile-editor-name-field"]
            waitFor(profileNameField)
            profileNameField.click()
            profileNameField.typeText("Docs Profile")
            app.buttons["Save"].click()
            waitFor(app.staticTexts["Docs Profile"])
            screenshot("settings-profiles")

            let toolsTab = app.descendants(matching: .any).matching(identifier: "settings-sidebar-tools").firstMatch
            waitFor(toolsTab)
            toolsTab.click()
            screenshot("settings-tools")

            let shortcutsTab = app.descendants(matching: .any).matching(identifier: "settings-sidebar-shortcuts")
                .firstMatch
            waitFor(shortcutsTab)
            shortcutsTab.click()
            screenshot("settings-shortcuts")

            let statusLineTab = app.descendants(matching: .any)
                .matching(identifier: "settings-sidebar-status-line").firstMatch
            waitFor(statusLineTab)
            statusLineTab.click()
            screenshot("settings-status-line")

            let addCustomField = settingsWindow.buttons["settings-statusline-add-custom-field-button"]
            waitFor(addCustomField)
            addCustomField.click()
            let customFieldLabel = app.textFields["custom-statusline-label-field"]
            let customFieldCommand = app.textViews["custom-statusline-command-field"]
            waitFor(customFieldLabel)
            waitFor(customFieldCommand)
            customFieldLabel.click()
            customFieldLabel.typeText("Connection")
            customFieldCommand.click()
            customFieldCommand.typeText("printf connected")
            let iconPicker = app.buttons["custom-statusline-icon-picker"]
            let harnessMenu = app.descendants(matching: .any)
                .matching(identifier: "custom-statusline-harness-menu").firstMatch
            waitFor(iconPicker)
            waitFor(harnessMenu)
            iconPicker.click()
            let iconSearch = app.textFields["custom-statusline-icon-search-field"]
            waitFor(iconSearch)
            iconSearch.typeText("network")
            screenshot("settings-status-line-custom-field-selector")
            app.typeKey(.escape, modifierFlags: [])
            waitForDisappear(iconSearch)
            harnessMenu.click()
            let claudeHarness = app.descendants(matching: .any)
                .matching(identifier: "custom-statusline-harness-claude").firstMatch
            waitFor(claudeHarness)
            screenshot("settings-status-line-custom-field-harnesses")
            app.buttons["custom-statusline-harness-done-button"].click()
            waitForDisappear(claudeHarness)
            app.buttons["Cancel"].click()
            waitForDisappear(customFieldLabel)

            let debugTab = app.descendants(matching: .any).matching(identifier: "settings-sidebar-debug").firstMatch
            waitFor(debugTab)
            debugTab.click()
            screenshot("settings-debug")
            app.typeKey("w", modifierFlags: .command)
            waitForDisappear(settingsWindow)
        }
        do {
            createTab(named: "Status")
            createPane(named: "idle-pane")
            waitFor(
                app.descendants(matching: .any)
                    .matching(identifier: "pane-activity-idle-idle-pane").firstMatch,
                timeout: 15
            )
            waitFor(app.descendants(matching: .any).matching(identifier: "status-line-row").firstMatch)
            screenshot("pane-status-indicators")

            let shellName = openShellHere(from: "idle-pane")
            let terminal = app.descendants(matching: .any)
                .matching(identifier: "pane-terminal-\(shellName)").firstMatch
            waitFor(terminal)
            terminal.click()
            typeTerminalCommand("printf '\\033]777;notify;Agent Session Manager;Permission needed for Bash\\007'")
            let notificationSidebar = app.descendants(matching: .any)
                .matching(identifier: "notification-sidebar").firstMatch
            waitFor(notificationSidebar, timeout: 10)
            waitFor(
                app.descendants(matching: .any).matching(identifier: "notification-row-\(shellName)").firstMatch,
                timeout: 10)
            screenshot("notification-sidebar")
        }
        do {
            createTab(named: "Focus")
            createPane(named: "reader")
            createPane(named: "worker")
            let readerHeader = app.descendants(matching: .any).matching(identifier: "pane-header-reader").firstMatch
            waitFor(readerHeader)
            readerHeader.doubleClick()
            waitFor(app.buttons["pane-show-all-reader"].firstMatch)
            screenshot("focused-pane")
            app.buttons["pane-show-all-reader"].click()
        }
    }

    func testTraceDashboard() {
        app.typeKey(",", modifierFlags: .command)
        let debugTab = app.descendants(matching: .any)
            .matching(identifier: "settings-sidebar-debug").firstMatch
        waitFor(debugTab)
        debugTab.click()
        let debugToggle = app.checkBoxes["settings-debug-mode-toggle"]
        waitFor(debugToggle)
        if debugToggle.value as? Int == 0 {
            debugToggle.click()
        }
        app.typeKey("w", modifierFlags: .command)

        createTab(named: "trace-demo")
        createPane(named: "worker")

        app.typeKey("d", modifierFlags: [.command, .shift])
        let dashboard = app.windows["Trace Dashboard"]
        waitFor(dashboard)
        XCTAssertEqual(round(dashboard.frame.width), 900)
        XCTAssertEqual(round(dashboard.frame.height), 664)

        let refreshButton = dashboard.buttons["trace-dashboard-refresh-button"]
        waitFor(refreshButton)
        refreshButton.click()

        let paneRow = dashboard.descendants(matching: .any)
            .matching(identifier: "trace-dashboard-pane-row").firstMatch
        waitFor(paneRow, timeout: 10)
        paneRow.click()
        XCTAssertTrue(paneRow.isSelected)

        let filterField = dashboard.textFields["trace-dashboard-filter-field"]
        waitFor(filterField, timeout: 10)

        screenshot("trace-dashboard")

        let traceRow = dashboard.descendants(matching: .any)
            .matching(identifier: "trace-dashboard-list-row").firstMatch
        waitFor(traceRow, timeout: 10)
        traceRow.click()

        let waterfall = dashboard.descendants(matching: .any)
            .matching(identifier: "trace-dashboard-waterfall").firstMatch
        waitFor(waterfall, timeout: 10)

        screenshot("trace-waterfall")
    }

    func testInvariantDashboardScreenshot() throws {
        app.typeKey(",", modifierFlags: .command)
        let debugTab = app.descendants(matching: .any)
            .matching(identifier: "settings-sidebar-debug").firstMatch
        waitFor(debugTab)
        debugTab.click()
        let debugToggle = app.checkBoxes["settings-debug-mode-toggle"]
        waitFor(debugToggle)
        if debugToggle.value as? Int == 0 {
            debugToggle.click()
        }
        app.typeKey("w", modifierFlags: .command)

        let temporaryDirectory = URL(fileURLWithPath: NSTemporaryDirectory())
        let existingStatusFiles = Set(
            (try? FileManager.default.contentsOfDirectory(
                at: temporaryDirectory,
                includingPropertiesForKeys: nil
            ))?
            .filter { $0.lastPathComponent.hasPrefix("agent-session-manager-status-") }
            .map(\.path) ?? []
        )
        createTab(named: "invariant-demo")
        createPane(named: "worker")

        let monitorFileExpectation = expectation(description: "Claude status-line monitor file exists")
        var monitorFile: URL?
        let deadline = Date().addingTimeInterval(10)
        repeat {
            monitorFile =
                (try? FileManager.default.contentsOfDirectory(
                    at: temporaryDirectory,
                    includingPropertiesForKeys: nil
                ))?
                .first {
                    $0.lastPathComponent.hasPrefix("agent-session-manager-status-")
                        && !existingStatusFiles.contains($0.path)
                }
            if monitorFile != nil {
                monitorFileExpectation.fulfill()
                break
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        } while Date() < deadline
        wait(for: [monitorFileExpectation], timeout: 0.1)
        XCTAssertNotNil(monitorFile)

        app.typeKey("i", modifierFlags: [.command, .shift])
        let dashboard = app.windows["Invariant Dashboard"]
        waitFor(dashboard)
        XCTAssertEqual(round(dashboard.frame.width), 900)
        XCTAssertEqual(round(dashboard.frame.height), 664)
        let refreshButton = dashboard.buttons["invariant-dashboard-refresh-button"]
        waitFor(refreshButton)

        refreshButton.click()

        screenshot("invariant-dashboard")
    }

    func testInactivePaneDimmingScreenshots() {
        createTab(named: "DimTab")
        createPane(named: "left")
        createPane(named: "middle")
        createPane(named: "right")
        let mainWindow = app.windows[mainWindowTitle]
        waitFor(mainWindow)

        let terminals = ["left", "middle", "right"].map { name in
            app.descendants(matching: .any).matching(identifier: "pane-terminal-\(name)").firstMatch
        }
        for terminal in terminals {
            waitFor(terminal, timeout: 25)
        }
        terminals[1].click()
        let middleName = app.staticTexts.matching(identifier: "pane-name-middle").firstMatch
        let middleActive = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", "active"), object: middleName)
        XCTAssertEqual(XCTWaiter.wait(for: [middleActive], timeout: 5), .completed)
        let textDeadline = Date().addingTimeInterval(20)
        var faded = terminals.map { brightestLuminance(of: $0) }
        while faded.contains(where: { $0 < 0.3 }) || faded[1] < 0.85, Date() < textDeadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
            faded = terminals.map { brightestLuminance(of: $0) }
        }
        XCTAssertGreaterThan(faded[1], 0.85, "Brightest terminal text (left, middle, right): \(faded)")
        XCTAssertGreaterThan(faded[0], 0.3, "Brightest terminal text (left, middle, right): \(faded)")
        XCTAssertGreaterThan(faded[2], 0.3, "Brightest terminal text (left, middle, right): \(faded)")
        screenshot("inactive-panes-default", app: app, window: mainWindow)

        app.typeKey(",", modifierFlags: .command)
        let panesTab = app.descendants(matching: .any).matching(identifier: "settings-sidebar-panes").firstMatch
        waitFor(panesTab)
        panesTab.click()
        let opacitySlider = app.sliders["settings-panes-inactive-pane-opacity"]
        let opacityLabel = app.staticTexts["settings-panes-inactive-pane-opacity-value"]
        waitFor(opacitySlider)
        opacitySlider.adjust(toNormalizedSliderPosition: 0)
        let lowered = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value IN %@", ["15%", "20%", "25%", "30%"]), object: opacityLabel)
        XCTAssertEqual(
            XCTWaiter.wait(for: [lowered], timeout: 5), .completed,
            "Inactive Pane Opacity after moving the slider down: \(String(describing: opacityLabel.value))")
        let loweredValue = String(describing: opacityLabel.value)
        screenshot("inactive-panes-lowered-settings-open", app: app, window: mainWindow)
        app.typeKey(",", modifierFlags: .command)
        waitForDisappear(opacitySlider)
        let loweredBrightness = terminals.map { brightestLuminance(of: $0) }
        let loweredComparison =
            "Brightest terminal text (left, middle, right) at 45%: \(faded), at \(loweredValue): \(loweredBrightness)"
        XCTAssertLessThan(loweredBrightness[0], faded[0] * 0.8, loweredComparison)
        XCTAssertLessThan(loweredBrightness[2], faded[2] * 0.8, loweredComparison)
        XCTAssertEqual(loweredBrightness[1], faded[1], accuracy: 0.1, loweredComparison)
        XCTAssertGreaterThan(loweredBrightness[0], 0.15, loweredComparison)
        XCTAssertGreaterThan(loweredBrightness[2], 0.15, loweredComparison)
        screenshot("inactive-panes-lowered", app: app, window: mainWindow)

        let middleHeader = app.descendants(matching: .any).matching(identifier: "pane-header-middle").firstMatch
        waitFor(middleHeader)
        middleHeader.doubleClick()
        let showAll = app.buttons["pane-show-all-middle"].firstMatch
        waitFor(showAll)
        screenshot("inactive-panes-focus-mode", app: app, window: mainWindow)
        showAll.click()
        waitFor(app.staticTexts["pane-name-left"].firstMatch)
        screenshot("inactive-panes-after-focus-mode", app: app, window: mainWindow)

        app.typeKey(",", modifierFlags: .command)
        waitFor(panesTab)
        panesTab.click()
        waitFor(opacitySlider)
        var attempts = 0
        while opacityLabel.value as? String != "100%", attempts < 5 {
            opacitySlider.adjust(toNormalizedSliderPosition: 1)
            attempts += 1
        }
        let reached100 = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", "100%"), object: opacityLabel)
        XCTAssertEqual(
            XCTWaiter.wait(for: [reached100], timeout: 5), .completed,
            "Inactive Pane Opacity after moving the slider: \(String(describing: opacityLabel.value)), slider position \(opacitySlider.normalizedSliderPosition)"
        )
        app.typeKey(",", modifierFlags: .command)
        waitForDisappear(opacitySlider)
        let unfaded = terminals.map { brightestLuminance(of: $0) }
        let comparison = "Brightest terminal text (left, middle, right) at 45%: \(faded), at 100%: \(unfaded)"
        XCTAssertLessThan(faded[0], unfaded[0] * 0.8, comparison)
        XCTAssertLessThan(faded[2], unfaded[2] * 0.8, comparison)
        XCTAssertEqual(faded[1], unfaded[1], accuracy: 0.1, comparison)
        XCTAssertGreaterThan(unfaded[0], 0.85, comparison)
        XCTAssertGreaterThan(unfaded[2], 0.85, comparison)
        screenshot("inactive-panes-100", app: app, window: mainWindow)
    }
}
