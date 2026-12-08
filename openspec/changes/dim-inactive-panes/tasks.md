# Tasks

## 1. Saved setting

- [ ] 1.1 Add `SettingsPersistence.PaneAppearanceConfig` with `inactivePaneOpacity`, `defaultInactivePaneOpacity = 0.7`, `inactivePaneOpacityRange = 0.15...1.0`, and a decoder that keeps only a finite in-range number and otherwise uses the default, saved as `pane-appearance-settings.json`. Add `AppSettings.inactivePaneOpacity`, initialized from the default, and load the file in `ContentView.task` next to `activity-indicator-settings.json`; verify `swift build` succeeds
- [ ] 1.2 Make `SettingsPersistence.save(_:to:)` return `Bool` with `@discardableResult`, `true` only when encoding and writing both succeed; verify `swift build` shows no new warnings at existing call sites
- [ ] 1.3 Add unit tests in `Tests/` following `Tests/SectionResizingPersistenceTests.swift`, using `PersistenceHelpers.overrideAppSupportSubdirectory`: a saved in-range value round-trips, and a missing file, a missing key, a non-numeric value, `0.05`, and `1.5` each load as the default; verify `swift test --filter PaneAppearance` passes

## 2. Fade inactive panes in the grid

- [ ] 2.1 In `PaneGridView`'s `ForEach(tab.panes)` loop, apply `.opacity` to each `PaneGridCell`: `appSettings.inactivePaneOpacity` when the tab has more than one pane, is not in Focus Pane mode, has its active pane among its panes, and this pane is not that active pane; `1` otherwise, with no animation. Add `.accessibilityValue` of "active" or "inactive" from `appState.activePaneID`; verify `swift build` succeeds and `make no-code-comments` passes
- [ ] 2.2 Add a UI test in `UITests/TabPaneFlowTests.swift` that creates a tab with two panes through the real sheets, asserts the pane elements report "active" and "inactive", clicks the inactive pane's terminal, and asserts the two values swap; verify it passes under `make test-ui-dev`
- [ ] 2.3 Following the Diataxis skill, update the active-pane description in `documentation/features/panes.md` to describe the fade, and add a "What you should see" line to `documentation/how-to/tabs-and-panes.md` saying that panes other than the active pane are faded; verify `make docs-check` and `scripts/test-release-publishing.sh` pass

## 3. Inactive Pane Opacity control

- [ ] 3.1 Add an "Appearance" section after "Layout" in `PanesContent` with a `SettingRow` titled "Inactive Pane Opacity" (default label "70%") holding a `Slider` over `inactivePaneOpacityRange` with step `0.05` and a percentage label, with the identifier `settings-panes-inactive-pane-opacity`. On change, save `PaneAppearanceConfig` and record `settings.inactive_pane_opacity.changed` with `before`, `after`, and `result` (`saved` or `save_failed`); verify `swift build` succeeds and `make lint` passes
- [ ] 3.2 Add the `settings.inactive_pane_opacity.changed` event and its attributes to the event catalog in `documentation/features/tracing.md`; verify `make docs-check` passes
- [ ] 3.3 Add a UI test following `UITests/SectionResizingSettingsFlowTests.swift`: open Settings → Panes, check the slider shows 70%, move it to its lowest position and check it shows 15%, relaunch without `--uitesting-skip-restore`, and check it still shows 15%; verify it passes under `make test-ui-dev`
- [ ] 3.4 Following the Diataxis skill, add a "Change how faded inactive panes are" section to `documentation/how-to/tabs-and-panes.md` using the exact Settings labels, and list the setting with its range and default in `documentation/features/panes.md`; verify `make docs-check` and `scripts/test-release-publishing.sh` pass

## 4. Automated checks

- [ ] 4.1 Run `make lint`, `make no-code-comments`, `make no-fixed-width-prose`, `swift test`, and `make test-ui-dev`; verify all pass

## 5. Final validation with Computer Use on a Dev build

- [ ] 5.1 Start a fresh owned Dev run with `scripts/recursive-development.sh start` from the implementation commit, and confirm with Computer Use that the window title shows the Dev build for this branch and commit; verify with a screenshot of the title
- [ ] 5.2 Create a tab with three panes and click the middle pane. Take a screenshot and verify that the middle pane, including its terminal text, is at full opacity and the outer two panes, including their terminal text, are visibly faded
- [ ] 5.3 Open Settings → Panes, drag Inactive Pane Opacity from 70% to 30% with the pane grid visible, and take screenshots at both values; verify the outer panes fade further while Settings is still open, and that keyboard focus stays in the Settings window during the drag
- [ ] 5.4 Set Inactive Pane Opacity to 100% and verify in a screenshot that no pane is faded. Then put a pane into Focus Pane mode and verify in a screenshot that it is at full opacity, and that leaving Focus Pane mode fades the other panes again
- [ ] 5.5 Stop the owned Dev run's PID and confirm the production app was untouched; record the screenshot links, commit, and run ID in the implementation pull request description
