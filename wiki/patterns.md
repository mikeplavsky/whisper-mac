<!-- wiki:sources: whisperer/whispererApp.swift, whisperer/WindowDelegateProxy.swift, whisperer/TranscriptionService.swift, whisperer/KeychainManager.swift, whisperer/ContentView.swift -->

# Patterns and Conventions

## Delegate Proxy for Close Interception

**What**: Wrapping the original `NSWindowDelegate` in a proxy that overrides `windowShouldClose` while forwarding everything else.
**Where**: [[wiki/modules/app-shell]] — [[whisperer/WindowDelegateProxy.swift|WindowDelegateProxy.swift]]
**Why**: SwiftUI doesn't expose `windowShouldClose` directly. The proxy pattern lets us intercept the close action without subclassing `NSWindow` or breaking SwiftUI's internal delegate.

`WindowDelegateProxy` stores a `weak` reference to the original delegate and uses `forwardingTarget(for:)` to pass through all unhandled selectors. Only `windowShouldClose` is overridden (returns `false` after calling `orderOut`).

Used by: [[wiki/features/menu-bar]]

## URL-Based Provider Detection

**What**: Determining API provider from the service URL rather than passing an explicit enum.
**Where**: [[wiki/modules/transcription]] — [[whisperer/TranscriptionService.swift|TranscriptionService.swift]]
**Why**: Decouples the HTTP client from UI state. The service only needs a URL and a key — it figures out the auth scheme itself. This makes it easy to test and means `IS_USING_AZURE` is purely a UI concern.

`Provider.detect(from:)` checks for `"openai.com"` or `"azure"` in the URL string. Unknown URLs default to OpenAI-style Bearer auth.

Used by: [[wiki/features/provider-switching]], [[wiki/features/transcription]]

## Task-Racing Timeout

**What**: Implementing request timeouts by racing the actual operation against a `Task.sleep` in a `ThrowingTaskGroup`.
**Where**: [[wiki/modules/transcription]] — [[whisperer/TranscriptionService.swift|TranscriptionService.swift]]
**Why**: `URLSessionConfiguration.timeoutIntervalForRequest` only triggers if no data is received within the interval. The task-racing approach gives a hard wall-clock deadline regardless of whether the server is slowly streaming data.

The `withTimeout(seconds:operation:)` free function adds two tasks to a group: the operation and a sleep. Whichever finishes first wins; the other is cancelled via `group.cancelAll()`.

Used by: [[wiki/features/transcription]]

## Singleton with Migration

**What**: A shared `KeychainManager` instance that handles both current operations and one-time migration from a previous storage backend.
**Where**: [[wiki/modules/credentials]] — [[whisperer/KeychainManager.swift|KeychainManager.swift]]
**Why**: API keys were originally stored in `UserDefaults` (insecure). The singleton pattern ensures migration runs exactly once through the single `shared` instance, and the `private init()` prevents accidental duplicate Keychain service names.

Used by: [[wiki/features/credential-management]]

## Callback-Based Component Wiring

**What**: Components communicate via closures set during initialization, rather than delegates or Combine publishers.
**Where**: [[wiki/modules/input-monitoring]] — `KeyboardMonitor.onGlobeKeyPress`, [[wiki/modules/status-bar]] — `StatusBarManager.setShowWindowCallback`
**Why**: For a small app with few components, closures are simpler than formal delegate protocols or reactive streams. Each component exposes a single callback property that the owner sets.

Used by: [[wiki/features/voice-recording]], [[wiki/features/menu-bar]]
