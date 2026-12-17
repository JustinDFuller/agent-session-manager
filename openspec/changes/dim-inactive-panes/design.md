# Design

## Context

Two different ideas in the code both get called "focus":

- **Active pane.** `AppState.activePaneID` is the pane that receives keystrokes. It is set by clicks (the left-mouse-down monitor in `App.swift`), by tab switches (`AppState.switchToTab`), by notification navigation, and by the `panes_focus` agent-control tool. `PaneView` uses it for the 3-point accent border. This change fades every pane except this one.
- **Focus Pane mode.** `Tab.focusedPaneID`, with `PaneView.isFocused` and `PaneGridCell.isFocused`, means one pane fills the tab and its siblings move off-screen. The new code reads Focus Pane mode only to turn the fade off while the tab is in it; it never uses these to decide which pane is active.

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

### `PaneGridView` decides each pane's opacity

In the `ForEach(tab.panes)` loop, `PaneGridView` computes one opacity per pane and passes it through `PaneGridCell` to `PaneView`. A pane is faded when all of these are true:

- the tab has more than one pane;
- the tab is not in Focus Pane mode (`focusedIndex == nil`);
- `appState.activePaneID` is one of the tab's panes;
- this pane is not the active pane.

Faded panes get `appSettings.inactivePaneOpacity`; every other pane gets `1`. No animation is attached, as AGENTS.md requires.

### Fade the SwiftUI parts and the terminal view separately

SwiftUI's `.opacity` does not reach an AppKit view hosted through `NSViewRepresentable`. A screenshot of a three-pane tab with `.opacity` on the whole cell showed the header and status-line text faded and the terminal text at full brightness. So `PaneView` applies the value to its SwiftUI parts: `.opacity` on the header, the divider under it, the status line's content, and the error, loading, and exit-prompt panels, and the same factor on the pane background and the inactive pane's thin outline. The active pane's accent border is never faded, because the active pane's value is always `1`. `PaneView` also passes the value to the two AppKit views it hosts: `TerminalRepresentable` and the status line's `ResizeHandle` set their view's `alphaValue` in `updateNSView`. `ResizeHandle` defaults the value to `1`, so its other uses are unchanged. No AppKit view is inside a SwiftUI `.opacity`, so none can be faded twice.

`TerminalRepresentable.updateNSView` focuses the terminal only when a pane becomes active, so re-rendering for a new opacity does not pull keyboard focus away from the Settings window.

Alternatives considered:

- `.opacity` on the whole `PaneGridCell`. Simplest, but it leaves the terminal, which is most of the pane, unfaded.
- A translucent color drawn over inactive panes. This needs a separate color for light and dark appearance, and `.allowsHitTesting(false)` so clicks still reach the terminal. It would also have to sit above the AppKit terminal view, which SwiftUI overlays do not reliably do.

### One settings type owns the range and default

Add `SettingsPersistence.PaneAppearanceConfig` next to `ActivityIndicatorConfig`, saved as `pane-appearance-settings.json` with the key `inactivePaneOpacity`. The type defines `defaultInactivePaneOpacity = 0.45` and `inactivePaneOpacityRange = 0.15...1.0`. Its decoder keeps a value only when it is a finite number inside the range, and otherwise uses the default. This is the same rule `LayoutSettings` applies to Tab Bar Height. The slider reads its range from the same constant.

`AppSettings` gets `inactivePaneOpacity: Double`, initialized from the default. `ContentView.task` loads the file in the same place it loads `activity-indicator-settings.json`, which comes after the `--uitesting-skip-restore` guard, so UI tests start from the default unless they relaunch without that flag.

A new file keeps this change from touching how any existing settings file is read. Alternatives considered:

- Adding the key to `activity-indicator-settings.json`. That file belongs to a different feature, and putting this key there would couple two unrelated settings in one file.
- Adding it to `LayoutSettings`. That type is about section sizes and pane-resize shortcuts.

### Settings control and its telemetry

Add a new "Appearance" section to `PanesContent`, after "Layout". It holds one `SettingRow` titled "Inactive Pane Opacity" with the default label "45%". The control is a `Slider` bound to `$appSettings.inactivePaneOpacity`, using the shared range with `step: 0.05`, followed by a percentage label. The slider's accessibility identifier is `settings-panes-inactive-pane-opacity`, and the percentage label's is `settings-panes-inactive-pane-opacity-value`. UI tests read the label, because the slider reports only a number to accessibility.

`.onChange` saves the file and records `settings.inactive_pane_opacity.changed` with `before`, `after`, and `result` set to `saved` or `save_failed`. This mirrors the Tab Bar Height control. Because of the 5% step, `onChange` fires at most 17 times across a full drag, so saving on every change is cheap.

To get a save result, the generic `SettingsPersistence.save(_:to:)` returns `Bool` and is marked `@discardableResult`. Existing callers do not change. The alternative was a new single-purpose save function, but it would have one call site, which AGENTS.md forbids.

The event is global, not tied to one pane, so it carries no pane or tab attributes. It is added to the event catalog in `documentation/features/tracing.md`.

### Accessibility value on the pane's name label

The pane name in each pane's header (`pane-name-<name>`) gets `.accessibilityValue(isActive ? "active" : "inactive")` and an explicit `.accessibilityLabel(pane.name)`. VoiceOver reads it as, for example, "reader, active", matching `TabButtonView`, which reports "active" and "inactive" for tabs. The value cannot go on the pane cell: the cell is an accessibility container, and macOS reports no value for containers. The explicit label is needed because a macOS text element otherwise reports its text as its value, which the new value would replace.

UI tests read this value to check pane state. Opacity cannot be read through accessibility, so the screenshot test measures it instead: it reads the brightest pixel of each terminal at the default, at a lowered value, and at 100%, and checks that each inactive terminal is dimmer at the lowered value than at the default and dimmer at the default than at 100%, while the active terminal is equally bright throughout. It also checks that inactive text stays visible at the lowered value and returns to full brightness at 100%. The lowered value is measured after Settings closes, because the Settings window covers part of the grid while it is open.

## Risks / Trade-offs

- [A future SwiftUI release might start applying `.opacity` to hosted AppKit views] → The terminal and resize-handle views are never inside a SwiftUI `.opacity`, so their fade comes only from `alphaValue` either way.
- [The pane background and the window chrome are nearly the same dark gray, so a faded pane's background barely changes] → The fade is visible mainly as dimmer text, which is where the eye looks. The 15% minimum keeps text readable enough to tell which pane is which.
- [Moving the slider re-renders every visible pane] → `PaneGridView` and each `PaneView` body re-run, and terminal views are reused, not recreated. The screenshot test captures the fade while Settings is still open.
- [A hand-edited or corrupt settings file] → It falls back to 45% and the app starts normally, as the spec requires. The fallback is not reported, which matches the other settings.

## Migration Plan

No migration. Until the user changes the setting, the new file does not exist, and everyone gets the 45% default on their first launch after updating. Rolling back means reverting the change. A leftover `pane-appearance-settings.json` is then ignored.
