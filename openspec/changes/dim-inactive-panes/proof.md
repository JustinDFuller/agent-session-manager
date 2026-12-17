# Proof

## Automated checks on the final code

Run on commit `79dbe3e`. The later commit `6e47f64` changes only `design.md`.

- `swift test`: 1,386 tests, 0 failures.
- `make lint`, `make no-code-comments`, `make no-fixed-width-prose`: pass.
- `make docs-check` and `scripts/test-release-publishing.sh`: pass.
- `make build-for-testing`: the UI test target, including the new tests, builds.

## New UI tests

Each of these passed in a targeted `xcodebuild test-without-building -only-testing:` run on an earlier commit of this branch. At the user's request, they were not rerun on the final code.

- `TabPaneFlowTests/testInactivePanesReportActiveState` passed with the active/inactive value on the pane name label. That code is unchanged in the final commit.
- `SectionResizingSettingsFlowTests/testInactivePaneOpacityEditPersistsAfterRelaunch` passed while the default was 70%. Since then, the default and the test's expected default have changed to 45%.
- `ScreenshotTests/testInactivePaneDimmingScreenshots` passed while the default was 70%, before the brightness checks were added.

## Screenshots

These were taken by `testInactivePaneDimmingScreenshots` in a real three-pane tab, with the middle pane active and the default at 70%. Inspected by eye:

- **Default (70%):** the left and right panes' terminal text, headers, and status lines are visibly dimmer than the middle pane's.
- **Lowered (20%), with Settings → Panes still open:** the outer panes' visible text is much fainter than at 70%.

## Manual check

The user ran a Dev build of this branch, opened a tab with several panes, and dragged Inactive Pane Opacity in Settings → Panes → Appearance while watching the panes change. Based on what they saw, they chose 45% as the default.

## Full UI suite

`make test-ui-dev` was stopped partway, at the user's request, because it needed the computer for too long. 23 tests passed.

The failures do not touch this change:

- One `ClaudeNotificationFlowTests` test timed out waiting for a real Claude event.
- Two `NotificationFlowTests` tests failed with "Not authorized for performing UI testing actions".
- After the user took back the computer, the remaining failures were the runner being unable to launch or terminate the app.

The new UI tests come later in the suite and did not run.

## Not done

At the user's request, `assets/img/docs/split-panes.png` was not regenerated, so the how-to guide's example image does not show the fade.
