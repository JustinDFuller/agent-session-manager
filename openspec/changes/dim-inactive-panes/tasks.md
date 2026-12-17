# Tasks

## 1. Saved setting

- [x] 1.1 Add `SettingsPersistence.PaneAppearanceConfig` with `inactivePaneOpacity`, `defaultInactivePaneOpacity = 0.45`, `inactivePaneOpacityRange = 0.15...1.0`, and a decoder that keeps only a finite in-range number and otherwise uses the default, saved as `pane-appearance-settings.json`. Add `AppSettings.inactivePaneOpacity`, initialized from the default, and load the file in `ContentView.task` next to `activity-indicator-settings.json`; verify `swift build` succeeds
- [x] 1.2 Make `SettingsPersistence.save(_:to:)` return `Bool` with `@discardableResult`, `true` only when encoding and writing both succeed; verify `swift build` shows no new warnings at existing call sites
- [x] 1.3 Add unit tests in `Tests/` following `Tests/SectionResizingPersistenceTests.swift`, using `PersistenceHelpers.overrideAppSupportSubdirectory`: a saved in-range value round-trips, and a missing key, a non-numeric value, `0.05`, and `1.5` each load as the default; verify `swift test --filter PaneAppearance` passes

## 2. Fade inactive panes in the grid

- [x] 2.1 In `PaneGridView`'s `ForEach(tab.panes)` loop, compute each pane's opacity and pass it through `PaneGridCell` to `PaneView`: `appSettings.inactivePaneOpacity` when the tab has more than one pane, is not in Focus Pane mode, has its active pane among its panes, and this pane is not that active pane; `1` otherwise, with no animation. In `PaneView`, apply it with `.opacity` to the header, the divider under it, the status line, and the error, loading, and exit-prompt panels, apply the same factor to the pane background and the inactive outline, and pass it to `TerminalRepresentable` and the status line's `ResizeHandle`, which set their view's `alphaValue`. Add `pane-appearance-settings.json` to the `reset-app-state` and `reset-app-state-dev` file lists. Give the pane name label an accessibility value of "active" or "inactive" and an explicit accessibility label of the pane name; verify `swift build` succeeds and `make no-code-comments` passes
- [ ] 2.2 Add a UI test in `UITests/TabPaneFlowTests.swift` that creates a tab with two panes through the real sheets, asserts the pane name labels report "active" and "inactive", clicks the inactive pane's terminal, and asserts the two values swap; verify it passes under `make test-ui-dev`
- [ ] 2.3 Following the Diataxis skill, update the active-pane description in `documentation/features/panes.md` to describe the fade, and add a "What you should see" line to `documentation/how-to/tabs-and-panes.md` saying that panes other than the active pane are faded by default, and replace `assets/img/docs/split-panes.png` with the `split-panes` screenshot from `ScreenshotTests` taken on this change so the guide's example shows the fade; verify `make docs-check` and `scripts/test-release-publishing.sh` pass

## 3. Inactive Pane Opacity control

- [x] 3.1 Add an "Appearance" section after "Layout" in `PanesContent` with a `SettingRow` titled "Inactive Pane Opacity" (default label "45%") holding a `Slider` over `inactivePaneOpacityRange` with step `0.05` and a percentage label, with the identifiers `settings-panes-inactive-pane-opacity` on the slider and `settings-panes-inactive-pane-opacity-value` on the label. On change, save `PaneAppearanceConfig` and record `settings.inactive_pane_opacity.changed` with `before`, `after`, and `result` (`saved` or `save_failed`); verify `swift build` succeeds and `make lint` passes
- [x] 3.2 Add the `settings.inactive_pane_opacity.changed` event and its attributes to the event catalog in `documentation/features/tracing.md`; verify `make docs-check` passes
- [ ] 3.3 Add a UI test following `UITests/SectionResizingSettingsFlowTests.swift`: open Settings → Panes, check the label shows 45%, move the slider and check the label changes, relaunch without `--uitesting-skip-restore`, and check the label shows the same value; verify it passes under `make test-ui-dev`
- [x] 3.4 Following the Diataxis skill, add a "Change how faded inactive panes are" section to `documentation/how-to/tabs-and-panes.md` using the exact Settings labels, and list the setting with its range and default in `documentation/features/panes.md`; verify `make docs-check` and `scripts/test-release-publishing.sh` pass

## 4. Automated checks

- [ ] 4.1 Run `make lint`, `make no-code-comments`, `make no-fixed-width-prose`, `swift test`, and `make test-ui-dev`; verify all pass

## 5. Final validation with screenshots of the Dev build

- [ ] 5.1 Add a screenshot test to `UITests/ScreenshotTests.swift` that uses the real sheets to create a tab with three panes, waits for all three terminals, clicks the middle pane's terminal, checks that the inactive terminals' text is dimmer than the active one's, and saves main-window screenshots in this order: at the default 45%; at a lower value, while Settings → Panes is still open, after moving Inactive Pane Opacity toward its lowest position there; at that value after closing Settings; with one pane in Focus Pane mode; after leaving Focus Pane mode; and at 100%, after checking that all three terminals' text is equally bright. Verify the test passes when run on its own with `TEST_RUNNER_SCREENSHOTS_OUTPUT_PATH` set, and writes those PNGs there
- [ ] 5.2 Look at each saved screenshot and verify: at 45%, the middle pane, including its terminal text, is at full opacity and the outer two panes, including their terminal text, are visibly faded; at the lower value, the outer panes are more faded, including while Settings is open; in Focus Pane mode, the shown pane is at full opacity; after leaving it, the outer panes are faded again; at 100%, no pane is faded
- [ ] 5.3 Record what each screenshot shows, the commit it was taken from, and the test result in `openspec/changes/dim-inactive-panes/proof.md`, and confirm the production app kept running untouched; verify the file names every screenshot from 5.1
