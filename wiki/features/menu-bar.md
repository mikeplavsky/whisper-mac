<!-- wiki:sources: whisperer/StatusBarManager.swift, whisperer/whispererApp.swift -->

# Menu Bar Integration

## What It Does

Whisperer runs as a menu-bar-only application with no Dock icon. A status bar icon shows the current state (idle, recording, transcribing) and provides a menu to show the app window or quit.

## User Journey

1. On launch, a waveform icon appears in the menu bar
2. While recording, the icon changes to a filled microphone
3. While transcribing, the icon changes to a pencil
4. Clicking the icon shows a menu: "Show App" and "Quit"
5. "Show App" brings the floating window to the front (or creates one if none exists)

## Implementation

| Component | File | Role |
|-----------|------|------|
| Status Bar | [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] | Creates `NSStatusItem`, manages icons and menu |
| App Lifecycle | [[whisperer/whispererApp.swift\|whispererApp.swift]] | Sets activation policy to `.accessory`, wires show-window callback |

Key modules: [[wiki/modules/status-bar]], [[wiki/modules/app-shell]]

## Architecture Decisions

- **Accessory activation policy**: `NSApplication.shared.setActivationPolicy(.accessory)` hides the app from the Dock and Cmd+Tab. This is set in `applicationDidFinishLaunching`, not in Info.plist, so it can be changed at runtime if needed.
- **Floating window**: The main window is set to `.floating` level with `.canJoinAllSpaces` collection behavior, making it visible on all Spaces and always above normal windows.
- **Hide-on-close**: `WindowDelegateProxy` intercepts the close button to hide the window instead of destroying it. This avoids the cost of recreating the SwiftUI view hierarchy and preserves state.

## Flow

Window show/hide is handled by `AppDelegate.showMainWindow()`. See [[wiki/modules/app-shell]] for the multi-step window discovery strategy.
