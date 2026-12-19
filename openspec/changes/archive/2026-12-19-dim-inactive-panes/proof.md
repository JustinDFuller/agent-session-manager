# Proof

## December 19 focused Dev run

All three cases passed against the application sources at `e36ad7c` with the screenshot test updates recorded in this commit. The Dev run used the `.xcode-dev` bundle identifier and captured six PNGs from the real three-pane flow.

- `ScreenshotTests/testInactivePaneDimmingScreenshots` verified that terminal contrast decreased from 100% to 45% to 15% in each inactive pane, held steady in the active pane, and stayed visible at 15%. It also exercised entering and leaving Focus Pane mode.
- `SectionResizingSettingsFlowTests/testInactivePaneOpacityEditPersistsAfterRelaunch` verified the 45% default and restored the edited value after relaunch.
- `TabPaneFlowTests/testInactivePanesReportActiveState` verified that clicking an inactive terminal switched the active and inactive accessibility values.

The first run passed the settings and accessibility tests. Its screenshot test expected nearly white terminal text, but the real harness displayed gray text. The revised test compares each pane's luminance range against its own measurements at the other opacity settings.

The reviewed screenshots show the fade at 45% and 15%, the slider set to 15% while Settings is open, and all panes at full opacity at 100%. The harnesses display their signed-out startup screens. [PR screenshots](https://gist.github.com/JustinDFuller-Agents/f8d4e9336ebda886835aa8e37ac19fa3)

Local unit tests, Swift format, SwiftLint, documentation, and the release publication contract also passed.

## Earlier automated checks

Run on commit `79dbe3e`. The later commit `6e47f64` changes only `design.md`.

- `swift test`: 1,386 tests, 0 failures.
- `make lint`, `make no-code-comments`, `make no-fixed-width-prose`: pass.
- `make docs-check` and `scripts/test-release-publishing.sh`: pass.
- `make build-for-testing`: the UI test target, including the new tests, builds.

## Earlier focused UI runs

Each of these passed in a targeted `xcodebuild test-without-building -only-testing:` run on an earlier commit of this branch. At the user's request, they were not rerun on the final code.

- `TabPaneFlowTests/testInactivePanesReportActiveState` passed with the active/inactive value on the pane name label. That code is unchanged in the final commit.
- `SectionResizingSettingsFlowTests/testInactivePaneOpacityEditPersistsAfterRelaunch` passed while the default was 70%. Since then, the default and the test's expected default have changed to 45%.
- `ScreenshotTests/testInactivePaneDimmingScreenshots` passed while the default was 70%, before the brightness checks were added.

## Earlier screenshots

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
