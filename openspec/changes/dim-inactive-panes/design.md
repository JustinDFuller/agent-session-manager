# Design

## Context

Two different ideas in the code both get called "focus":

- **Active pane.** `AppState.activePaneID` is the pane that receives keystrokes. It is set by clicks (the left-mouse-down monitor in `App.swift`), by tab switches (`AppState.switchToTab`), by notification navigation, and by the `panes_focus` agent-control tool. `PaneView` uses it for the 3-point accent border. This change fades every pane except this one.
- **Focus Pane mode.** `Tab.focusedPaneID`, with `PaneView.isFocused` and `PaneGridCell.isFocused`, means one pane fills the tab and its siblings move off-screen. The new code must not read these to decide what to fade.

Each tab renders as `PaneGridView` → `PaneGridLayout` → one `PaneGridCell` per pane → `PaneView` → `TerminalRepresentable`, which hosts SwiftTerm's AppKit view. `PaneGridView` already reads `appState.activePaneID` and `tab.focusedPaneID` while building cells.

Settings live on the shared `@Observable` `AppSettings` object. The main window and the Settings window share the same instance, so any view that reads a property re-renders when it changes. That is the path that makes Tab Bar Height apply live. Each settings area is saved to its own small JSON file in Application Support and read once at launch in `ContentView.task`.

## Goals / Non-Goals

**Goals:**

- Fading is decided in one place, from the active pane, the tab's pane count, and whether the tab is in Focus Pane mode.
- The allowed range and the default are defined once and shared by the slider and the saved-file decoder.
- Changing the slider never recreates or refocuses terminal views.

**Non-Goals:**

- A general pane appearance system, such as colors or blur.
- Reporting a bad saved value as an invariant. Other settings fall back silently, and this one matches them.

## Decisions

### Apply opacity to the whole grid cell in `PaneGridView`

In the `ForEach(tab.panes)` loop, apply `.opacity(...)` to each `PaneGridCell`. A cell is faded when all of these are true:

- the tab has more than one pane;
- the tab is not in Focus Pane mode (`focusedIndex == nil`);
- `appState.activePaneID` is one of the tab's panes;
- this pane is not the active pane.

Faded cells use `appSettings.inactivePaneOpacity`; every other cell uses `1`. No animation is attached, as AGENTS.md requires.

Only `PaneGridView` reads the opacity setting, so moving the slider re-renders the grid but not `PaneView`. `TerminalRepresentable.updateNSView` focuses the terminal only when a pane becomes active, so re-rendering does not pull keyboard focus away from the Settings window.

Alternatives considered:

- A translucent color drawn over inactive panes. This needs a separate color for light and dark appearance, and `.allowsHitTesting(false)` so clicks still reach the terminal. Opacity has neither problem.
- Setting `alphaValue` on the terminal's AppKit view. This would fade only the terminal, not the pane header or status line, and would put a display rule inside the terminal bridge.

### One settings type owns the range and default

Add `SettingsPersistence.PaneAppearanceConfig` next to `ActivityIndicatorConfig`, saved as `pane-appearance-settings.json` with the key `inactivePaneOpacity`. The type defines `defaultInactivePaneOpacity = 0.7` and `inactivePaneOpacityRange = 0.15...1.0`. Its decoder keeps a value only when it is a finite number inside the range, and otherwise uses the default. This is the same rule `LayoutSettings` applies to Tab Bar Height. The slider reads its range from the same constant.

`AppSettings` gets `inactivePaneOpacity: Double`, initialized from the default. `ContentView.task` loads the file in the same place it loads `activity-indicator-settings.json`, which comes after the `--uitesting-skip-restore` guard, so UI tests start from the default unless they relaunch without that flag.

A new file keeps this change from touching how any existing settings file is read. Alternatives considered:

- Adding the key to `activity-indicator-settings.json`. That file belongs to a different feature, and putting this key there would couple two unrelated settings in one file.
- Adding it to `LayoutSettings`. That type is about section sizes and pane-resize shortcuts.

### Settings control and its telemetry

Add a new "Appearance" section to `PanesContent`, after "Layout". It holds one `SettingRow` titled "Inactive Pane Opacity" with the default label "70%". The control is a `Slider` bound to `$appSettings.inactivePaneOpacity`, using the shared range with `step: 0.05`, followed by a percentage label. Its accessibility identifier is `settings-panes-inactive-pane-opacity`.

`.onChange` saves the file and records `settings.inactive_pane_opacity.changed` with `before`, `after`, and `result` set to `saved` or `save_failed`. This mirrors the Tab Bar Height control. Because of the 5% step, `onChange` fires at most 17 times across a full drag, so saving on every change is cheap.

To get a save result, the generic `SettingsPersistence.save(_:to:)` returns `Bool` and is marked `@discardableResult`. Existing callers do not change. The alternative was a new single-purpose save function, but it would have one call site, which AGENTS.md forbids.

The event is global, not tied to one pane, so it carries no pane or tab attributes. It is added to the event catalog in `documentation/features/tracing.md`.

### Accessibility value on the pane cell

`PaneGridCell` already sets `.accessibilityElement(children: .contain)` and the identifier `pane-<name>`. `PaneGridView` adds `.accessibilityValue(isActive ? "active" : "inactive")` to each cell. This matches `TabButtonView`, which already reports "active" and "inactive" for tabs. UI tests read this value to check pane state. Opacity itself cannot be read through accessibility, so the visual check is done on a Dev build (tasks group 5).

## Risks / Trade-offs

- [SwiftUI `.opacity` might not fade the hosted AppKit terminal view] → Group 5 checks this on a Dev build with screenshots before the change is finished. If the terminal does not fade, the fallback is to set the hosted view's `alphaValue` from the same faded/not-faded decision, passed into `TerminalRepresentable`.
- [At low opacity, the window background shows through the pane's opaque background, so faded panes take on the window chrome color] → This is expected for a fade. The 15% minimum keeps text readable enough to tell which pane is which.
- [Moving the slider re-renders every visible pane grid] → Only `PaneGridView`'s body re-runs, and terminal views are reused, not recreated. Live dragging is part of the Dev-build check.
- [A hand-edited or corrupt settings file] → It falls back to 70% and the app starts normally, as the spec requires. The fallback is not reported, which matches the other settings.

## Migration Plan

No migration. Until the user changes the setting, the new file does not exist, and everyone gets the 70% default on their first launch after updating. Rolling back means reverting the change. A leftover `pane-appearance-settings.json` is then ignored.
