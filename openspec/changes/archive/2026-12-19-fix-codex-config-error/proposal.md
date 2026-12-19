## Why

Codex 0.179.0 rejects the app's `hooks.StopFailure` override and exits before opening an interactive prompt. Agent Session Manager supplies that argument whenever it launches a Codex pane.

## What Changes

- Launch Codex panes with the supported `SessionStart`, `UserPromptSubmit`, and `Stop` lifecycle hooks.
- Preserve pane-scoped status reporting and pass through the user's CLI arguments.
- Limit the change to the app-generated Codex launch arguments.

## Capabilities

### New Capabilities

- `codex-pane-launch`: Codex pane startup and lifecycle hook compatibility.

### Modified Capabilities

None.

## Impact

New, restarted, and restored Codex panes receive the corrected launch arguments through the shared command builder.
