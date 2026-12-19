## Context

The shared Codex command builder already appends lifecycle hook overrides to every launch. Codex 0.179.0 accepts the three supported overrides and rejects `hooks.StopFailure`. The same command reaches the interactive prompt once that one override is removed.

## Goals

Restore Codex pane startup and retain the lifecycle hooks that bind its status line to the running session.

## Decisions

Remove `StopFailure` from the shared Codex hook list. Retain the existing command prefix, hook payload, and user argument order. Keep using the current terminal process and status provider traces for startup and hook binding.

## Validation

Assert the exact app-owned hook arguments and the user argument suffix in the existing command builder test. Use a real Codex pane in a Dev build to verify a prompt response, status line model, restart, and restore, and capture a screenshot of the working pane.
