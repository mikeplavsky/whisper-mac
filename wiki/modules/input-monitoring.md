<!-- wiki:sources: whisperer/KeyboardMonitor.swift -->

# Input Monitoring

## Responsibility

Detects Globe key press and release events system-wide, enabling the push-to-talk recording trigger. Also detects the Control modifier for proofreading mode.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/KeyboardMonitor.swift\|KeyboardMonitor.swift]] | Global event monitor for `flagsChanged` events on key code `0x3F` |

## Public Interfaces

- **`KeyboardMonitor`** — class that starts monitoring on `init()`.
  - `onGlobeKeyPress: ((Bool, Bool) -> Void)?` — callback fired with `(isGlobePressed, isControlPressed)`.
  - `stopMonitoring()` — removes the event monitor.
- **`isGlobeKeyPressed() -> Bool`** — free function that polls `CGEventSource.keyState(.hidSystemState, key: 0x3F)`.

## How It Works

1. `NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged)` registers a system-wide listener.
2. When any modifier key changes, the callback checks `event.keyCode == 0x3F` (Globe key).
3. It calls `isGlobeKeyPressed()` to get the current pressed state (the event itself doesn't directly indicate press vs release for the Globe key).
4. Control modifier state is read from `event.modifierFlags.contains(.control)`.
5. Both booleans are passed to the `onGlobeKeyPress` closure, which `ContentView` sets up during `onAppear`.

## Features Supported

This module implements:
- [[wiki/features/voice-recording]] — Globe key press starts recording, release stops it

## Dependencies

- `Cocoa` (system framework)
- Requires **Input Monitoring** permission in System Settings > Privacy & Security

## Used By

- [[wiki/modules/app-shell]] — `AppDelegate` creates and owns the `KeyboardMonitor` instance
- [[wiki/modules/ui]] — `ContentView.setupKeyboardMonitor()` sets the `onGlobeKeyPress` callback

## Error Handling

No error handling — if Input Monitoring permission is denied, `addGlobalMonitorForEvents` silently returns `nil` and no events are received. The app doesn't currently detect or warn about this.

## Tests

No dedicated tests for this module.

## Open Questions

- The app doesn't detect or warn when Input Monitoring permission is missing. The user gets no feedback — Globe key simply does nothing.

## Related Pages

- [[wiki/architecture/overview]]
- [[wiki/flows/record-transcribe-type]]
