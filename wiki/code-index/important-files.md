<!-- wiki:sources: whisperer/whispererApp.swift, whisperer/ContentView.swift, whisperer/TranscriptionService.swift, whisperer/KeyboardMonitor.swift, whisperer/KeyboardManager.swift, whisperer/StatusBarManager.swift, whisperer/KeychainManager.swift, whisperer/HistoryView.swift, whisperer/TranscriptionRecord.swift, whisperer/WindowAccessor.swift, whisperer/WindowDelegateProxy.swift -->

# Important Files

Quick reference to every source file in the codebase.

| File | Module | Purpose |
|------|--------|---------|
| [[whisperer/whispererApp.swift\|whispererApp.swift]] | [[wiki/modules/app-shell\|App Shell]] | `@main` entry, `AppDelegate`, window lifecycle and floating window config |
| [[whisperer/ContentView.swift\|ContentView.swift]] | [[wiki/modules/ui\|UI]] | Main view — recording state, settings form, provider toggle, orchestrates all services |
| [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] | [[wiki/modules/transcription\|Transcription]] | Whisper API client with OpenAI/Azure provider detection and multipart upload |
| [[whisperer/TranscriptionRecord.swift\|TranscriptionRecord.swift]] | [[wiki/modules/transcription\|Transcription]] | SwiftData `@Model` for persisted transcription history |
| [[whisperer/KeyboardMonitor.swift\|KeyboardMonitor.swift]] | [[wiki/modules/input-monitoring\|Input Monitoring]] | Global `flagsChanged` event monitor for Globe key detection |
| [[whisperer/KeyboardManager.swift\|KeyboardManager.swift]] | [[wiki/modules/text-injection\|Text Injection]] | Simulates per-character keystrokes via `CGEvent` to type text into any app |
| [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] | [[wiki/modules/status-bar\|Status Bar]] | Menu bar icon with state-driven icons and "Show App" / "Quit" menu |
| [[whisperer/KeychainManager.swift\|KeychainManager.swift]] | [[wiki/modules/credentials\|Credentials]] | Keychain CRUD for API keys, migration from `UserDefaults` |
| [[whisperer/HistoryView.swift\|HistoryView.swift]] | [[wiki/modules/ui\|UI]] | Transcription history list, detail view, copy/delete actions |
| [[whisperer/WindowAccessor.swift\|WindowAccessor.swift]] | [[wiki/modules/app-shell\|App Shell]] | `NSViewRepresentable` that exposes the hosting `NSWindow` to SwiftUI |
| [[whisperer/WindowDelegateProxy.swift\|WindowDelegateProxy.swift]] | [[wiki/modules/app-shell\|App Shell]] | Intercepts `windowShouldClose` to hide instead of destroy |
