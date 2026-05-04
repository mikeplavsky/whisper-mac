<!-- wiki:sources: whisperer/whispererApp.swift, whisperer/WindowAccessor.swift, whisperer/WindowDelegateProxy.swift -->

# App Shell

## Responsibility

Manages the application lifecycle, window creation, and the floating-window behavior that makes Whisperer persist across macOS Spaces. This module ensures the app runs as a menu-bar-only accessory (no Dock icon) and that closing the window hides it rather than destroying it.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/whispererApp.swift\|whispererApp.swift]] | `@main` entry point, `AppDelegate` with window discovery and lifecycle |
| [[whisperer/WindowAccessor.swift\|WindowAccessor.swift]] | `NSViewRepresentable` bridge that exposes the hosting `NSWindow` to SwiftUI |
| [[whisperer/WindowDelegateProxy.swift\|WindowDelegateProxy.swift]] | Intercepts `windowShouldClose` to hide-on-close instead of destroy |

## Public Interfaces

- **`whispererApp`** — The `@main` `App` struct. Creates a `ModelContainer` for SwiftData persistence and passes `KeyboardMonitor` + `StatusBarManager` into `ContentView`.
- **`AppDelegate`** — `NSApplicationDelegate` that owns the `KeyboardMonitor` and `StatusBarManager` singletons. Exposes `attachWindowIfNeeded(_:)` for late window binding.
- **`WindowAccessor`** — Used by `ContentView` as a `.background` modifier to capture the `NSWindow` reference from within SwiftUI.
- **`WindowDelegateProxy`** — Wraps the original `NSWindowDelegate`, overriding `windowShouldClose` to call `orderOut` instead. Forwards all other delegate messages via `forwardingTarget(for:)`.

## Features Supported

This module implements:
- [[wiki/features/menu-bar]] — configures the app as `.accessory` (no Dock icon), wires the status bar "Show App" callback
- [[wiki/features/voice-recording]] — owns the `KeyboardMonitor` instance that `ContentView` uses

## Dependencies

- `SwiftUI`, `SwiftData`, `OSLog` (system frameworks)
- [[wiki/modules/input-monitoring]] — creates and owns the `KeyboardMonitor`
- [[wiki/modules/status-bar]] — creates and owns the `StatusBarManager`

## Used By

- [[wiki/modules/ui]] — `ContentView` receives `KeyboardMonitor` and `StatusBarManager` from `AppDelegate`

## Data Structures

- **`ModelContainer`** — configured in `whispererApp.init()` with a store at `~/Library/Application Support/{bundleID}/TranscriptionHistory.store`
- **`OpenWindowActionCaptureView`** — private helper view that captures `@Environment(\.openWindow)` and passes it to `AppDelegate` so new windows can be created programmatically

## Window Management Details

The `AppDelegate` uses a multi-step strategy to find and configure the main window:

1. On launch, it polls up to 10 times (50ms apart) for a titled, non-status-bar window via `waitForMainWindowCandidate`.
2. Once found, `configureMainWindow` sets `.floating` level, `canJoinAllSpaces` + `fullScreenAuxiliary` collection behavior, and a default 200x300 frame.
3. If the user triggers "Show App" from the menu bar and no window exists, `showMainWindow` calls `openWindowAction(id: "main")` to create a fresh SwiftUI window, then polls for it.
4. `WindowDelegateProxy` prevents the window from being destroyed on close — `windowShouldClose` returns `false` after calling `orderOut`.

## Tests

No dedicated tests for this module.

## Related Pages

- [[wiki/architecture/overview]]
- [[wiki/flows/record-transcribe-type]]
