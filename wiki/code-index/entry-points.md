<!-- wiki:sources: whisperer/whispererApp.swift -->

# Entry Points

Whisperer has a single entry point — the `@main` app struct — plus a global keyboard event monitor that acts as the primary interaction trigger.

| Entry Point | File | Type | Description |
|-------------|------|------|-------------|
| `@main whispererApp` | [[whisperer/whispererApp.swift\|whispererApp.swift]] | App main | SwiftUI app struct; creates the `ModelContainer`, wires up `AppDelegate` |
| `AppDelegate.applicationDidFinishLaunching` | [[whisperer/whispererApp.swift\|whispererApp.swift]] | App lifecycle | Hides dock icon, configures status bar, finds and configures the main window |
| `KeyboardMonitor.startMonitoring` | [[whisperer/KeyboardMonitor.swift\|KeyboardMonitor.swift]] | Global event monitor | Listens for Globe key (0x3F) press/release via `NSEvent.addGlobalMonitorForEvents` |
