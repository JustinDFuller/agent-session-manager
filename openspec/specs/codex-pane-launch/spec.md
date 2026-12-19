# codex-pane-launch Specification

## Purpose
Defines startup behavior for Codex panes and how lifecycle hooks provide pane-scoped session status.

## Requirements

### Requirement: App-generated Codex lifecycle hooks are supported

Agent Session Manager SHALL launch Codex panes with app-owned `SessionStart`, `UserPromptSubmit`, and `Stop` lifecycle hooks and SHALL pass the user's CLI arguments through in their original order.

#### Scenario: Codex starts from each pane launch path

- **WHEN** a user opens or restarts a Codex pane, or the app restores one from an existing checkout
- **THEN** the app-generated hook configuration SHALL be accepted by Codex 0.179.0 and the pane SHALL reach its interactive prompt when the user's Codex configuration permits it

#### Scenario: Codex writes pane-scoped session status

- **WHEN** a supported app-owned lifecycle hook reports the running Codex session
- **THEN** the app SHALL use that report to bind the pane's status line to its own session
