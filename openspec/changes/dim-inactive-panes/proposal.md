# Proposal

## Why

When a tab shows several panes side by side, the only sign of which pane is receiving keystrokes is a thin accent border around it. At a glance it is easy to type into the wrong pane. Fading every other pane makes the active pane obvious without changing the layout.

## What Changes

- In a tab that shows two or more panes side by side, every pane except the active pane is drawn faded. The active pane is the one that receives keystrokes. Clicking or switching to another pane moves the fade immediately.
- A new **Inactive Pane Opacity** slider in Settings → Panes controls how faded those panes are. It runs from 15% to 100%, defaults to 45%, and 100% turns the fade off. The 15% minimum matches Ghostty's `unfocused-split-opacity` setting.
- Moving the slider updates the panes on screen right away, with no restart, and the chosen value is kept across relaunches.
- A saved value that is missing, unreadable, or outside the allowed range is replaced by the 45% default.
- The active pane's accent border stays as it is.
- Each pane reports to accessibility whether it is the active pane.

## Capabilities

### New Capabilities

- `inactive-pane-dimming`: how panes other than the active pane are faded, and the user setting that controls how much.

### Modified Capabilities

None. Focus Pane mode, which shows one pane and hides the others, keeps its existing behavior, since no other pane is visible to fade.

## Impact

- Code: the pane grid and pane views in `Sources/AgentSessionManager/Views/`, the shared settings object and settings persistence, and the Panes section of the Settings window.
- Data: one new small settings file in the app's Application Support folder. Existing settings files are unchanged.
- Documentation: the pane feature reference and the tabs-and-panes how-to guide describe the fade and the new setting.
- Dependencies: none.

## Out of Scope

- Watching settings files on disk so hand edits apply without a restart. Settings are changed through the Settings window.
- An agent-control (MCP) tool for changing this setting.
- Fading panes when the app or its window is not frontmost. The fade depends only on which pane is active within the tab.
- Changing how Focus Pane mode looks, or changing the active pane's border.
- Animating the fade.

## Follow-ups after merge

- Add UI tests for the scenarios that have no automated test yet: a one-pane tab is not faded, a tab with no active pane is not faded, a faded pane still shows output, a faded pane's right-click menu still opens, and the lowest setting shows 15%.
- Measure the fade while Settings is still open. This needs a way to keep the Settings window from covering the panes in the screenshot test.
- Regenerate `assets/img/docs/split-panes.png` with the screenshot test so the how-to guide's example shows the fade.
