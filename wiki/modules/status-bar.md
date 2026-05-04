<!-- wiki:sources: whisperer/StatusBarManager.swift -->

# Status Bar

## Responsibility

Manages the macOS menu bar icon and its context menu. Provides visual feedback about the app's current state (idle, recording, transcribing) through icon changes.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] | Creates `NSStatusItem`, manages icon state, builds the menu |

## Public Interfaces

- **`StatusBarManager`** — class (not formally a singleton, but only one instance is created by `AppDelegate`).
  - `setRecording(_ recording: Bool)` — switches icon to `mic.fill` or back to idle.
  - `setTranscribing(_ transcribing: Bool)` — switches icon to `pencil` or back to idle.
  - `setShowWindowCallback(_ callback: @escaping () -> Void)` — called by `AppDelegate` on launch.
  - `setClearAPIKeyCallback(_ callback: @escaping () -> Void)` — called by `ContentView` on appear.

## Icon States

| State | SF Symbol | Trigger |
|-------|-----------|---------|
| Idle | `waveform` | Default / recording stopped / transcription complete |
| Recording | `mic.fill` | `setRecording(true)` called from `ContentView` |
| Transcribing | `pencil` | `setTranscribing(true)` called from `ContentView` |

All icons use `isTemplate = true` so they adapt to light/dark menu bar.

## Menu Items

1. **Show App** — calls `onShowWindow` callback → `AppDelegate.showMainWindow()`
2. *(separator)*
3. **Quit** — `NSApplication.terminate`

## Features Supported

This module implements:
- [[wiki/features/menu-bar]] — the menu bar icon and context menu

## Dependencies

- `SwiftUI`, `OSLog` (system frameworks)
- No internal module dependencies

## Used By

- [[wiki/modules/app-shell]] — `AppDelegate` creates the instance and sets the show-window callback
- [[wiki/modules/ui]] — `ContentView` calls `setRecording`, `setTranscribing`, and `setClearAPIKeyCallback`

## Tests

No dedicated tests for this module.

## Related Pages

- [[wiki/architecture/overview]]
