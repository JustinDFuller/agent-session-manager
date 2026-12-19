# inactive-pane-dimming Specification

## Purpose

Makes the active pane easy to spot by fading the other panes in the same tab, with a user setting for how strong the fade is.

## Requirements

### Requirement: Panes other than the active pane are faded

The active pane is the pane that receives keystrokes. In a tab that shows two or more panes side by side, every pane other than the active pane MUST be drawn at the Inactive Pane Opacity setting, and the active pane MUST be drawn at full opacity. The whole pane fades, including its header and status line. When the active pane changes, the fade MUST move with it immediately and without animation.

#### Scenario: Three panes with one active

- **WHEN** a tab shows three panes side by side and the second pane is active
- **THEN** the second pane is drawn at full opacity and the first and third panes are drawn at the Inactive Pane Opacity setting

#### Scenario: Clicking a faded pane

- **WHEN** a user clicks a faded pane
- **THEN** that pane becomes active and is drawn at full opacity, and the previously active pane is drawn faded

#### Scenario: Tab with one pane

- **WHEN** a tab shows a single pane
- **THEN** that pane is drawn at full opacity

#### Scenario: Tab with no active pane

- **WHEN** a tab shows two or more panes and none of them is active
- **THEN** every pane in the tab is drawn at full opacity

### Requirement: Faded panes stay fully usable

Fading MUST change only how a pane looks. A faded pane MUST keep showing live terminal output and MUST respond to clicks, right-clicks, drag and drop, and its header controls exactly as it would at full opacity. The active pane's accent border MUST be unchanged.

#### Scenario: Output in a faded pane

- **WHEN** a program writes output in a faded pane
- **THEN** the output appears in that pane as it is written

#### Scenario: Context menu on a faded pane

- **WHEN** a user right-clicks a faded pane
- **THEN** that pane's context menu opens

### Requirement: Focus Pane mode is not faded

While a tab is in Focus Pane mode, the one pane it shows MUST be drawn at full opacity. When the tab leaves Focus Pane mode, panes other than the active pane MUST be faded again.

#### Scenario: Entering Focus Pane mode

- **WHEN** a user puts a pane of a three-pane tab into Focus Pane mode
- **THEN** that pane fills the tab and is drawn at full opacity

#### Scenario: Leaving Focus Pane mode

- **WHEN** a user leaves Focus Pane mode in a three-pane tab
- **THEN** the active pane is drawn at full opacity and the other two panes are drawn faded

### Requirement: Inactive Pane Opacity setting

The Panes section of the Settings window MUST offer an Inactive Pane Opacity control that shows its value as a percentage. Its range MUST be 15% to 100% in 5% steps, and its default MUST be 45%. At 100%, no pane is faded.

#### Scenario: First launch

- **WHEN** a user opens Settings → Panes without ever having changed the setting
- **THEN** Inactive Pane Opacity shows 45% and panes other than the active pane are drawn at 45% opacity

#### Scenario: Turning the fade off

- **WHEN** a user sets Inactive Pane Opacity to 100%
- **THEN** every pane is drawn at full opacity

#### Scenario: Strongest fade

- **WHEN** a user moves Inactive Pane Opacity to its lowest position
- **THEN** it shows 15% and panes other than the active pane are drawn at 15% opacity

### Requirement: Opacity changes apply immediately

Changing Inactive Pane Opacity MUST update every visible pane as the control moves, with no restart and no need to switch tabs or panes.

#### Scenario: Adjusting with panes visible

- **WHEN** a tab shows three panes and a user moves Inactive Pane Opacity from 45% to 25%
- **THEN** the two panes other than the active pane are drawn at 25% opacity while Settings is still open

### Requirement: Opacity setting persists

The chosen Inactive Pane Opacity MUST be kept when the app quits and is opened again. If the saved value is missing, unreadable, or outside 15% to 100%, the app MUST use 45% instead and MUST still start normally.

#### Scenario: Relaunch keeps the value

- **WHEN** a user sets Inactive Pane Opacity to 50%, quits the app, and opens it again
- **THEN** Inactive Pane Opacity shows 50% and panes other than the active pane are drawn at 50% opacity

#### Scenario: Saved value out of range

- **WHEN** the app starts and the saved Inactive Pane Opacity is 5%
- **THEN** the app starts normally and Inactive Pane Opacity shows 45%

### Requirement: Panes report whether they are active

Each pane MUST expose to accessibility whether it is the active pane, with the value "active" for the active pane and "inactive" for every other pane.

#### Scenario: Reading pane state with accessibility tools

- **WHEN** a tab shows two panes and the first is active
- **THEN** the first pane reports "active" and the second reports "inactive"
