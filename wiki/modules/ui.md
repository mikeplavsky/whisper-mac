<!-- wiki:sources: whisperer/ContentView.swift, whisperer/HistoryView.swift -->

# UI

## Responsibility

Provides the SwiftUI views for the application: the main recording/settings interface and the transcription history browser. `ContentView` is the central orchestrator — it wires up keyboard monitoring, manages recording state, invokes the transcription service, and dispatches results to text injection.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/ContentView.swift\|ContentView.swift]] | Main view: settings form, recording state, provider toggle, service orchestration |
| [[whisperer/HistoryView.swift\|HistoryView.swift]] | Transcription history list, detail view with copy/delete |

## Public Interfaces

### ContentView

- `init(keyboardMonitor:statusBarManager:)` — injected from `AppDelegate` via `whispererApp.body`.
- `startRecording()` / `stopRecording()` — create/stop `AVAudioRecorder`, send audio to `TranscriptionService`.

### HistoryView

- `HistoryView()` — uses `@Query` to load `TranscriptionRecord` entries sorted by date descending.
- `TranscriptionDetailView(record:onBack:)` — full-text view with copy button.
- `TranscriptionRowView(record:)` — list row with 2-line preview and timestamp.

## Features Supported

This module implements:
- [[wiki/features/voice-recording]] — `startRecording()` / `stopRecording()` manage `AVAudioRecorder`
- [[wiki/features/transcription]] — `stopRecording()` creates `TranscriptionService` and calls `transcribe`
- [[wiki/features/text-injection]] — calls `KeyboardManager.typeText()` with the result
- [[wiki/features/provider-switching]] — Toggle and settings form for OpenAI vs Azure
- [[wiki/features/transcription-history]] — `HistoryView` and SwiftData persistence
- [[wiki/features/credential-management]] — API key input fields, save logic, clear callback

## Dependencies

- `AVFoundation`, `SwiftUI`, `SwiftData` (system frameworks)
- [[wiki/modules/input-monitoring]] — receives `KeyboardMonitor`, sets `onGlobeKeyPress` callback
- [[wiki/modules/status-bar]] — calls `setRecording`, `setTranscribing`, `setClearAPIKeyCallback`
- [[wiki/modules/transcription]] — creates `TranscriptionService` per request, inserts `TranscriptionRecord`
- [[wiki/modules/text-injection]] — calls `KeyboardManager.typeText()`
- [[wiki/modules/credentials]] — reads/writes `KeychainManager.shared`

## Used By

- [[wiki/modules/app-shell]] — `whispererApp` creates `ContentView` with injected dependencies

## Data Structures

**Recording settings:** M4A format, 16kHz sample rate, mono channel, high-quality AAC. Files are written to the system temp directory with a UUID filename and deleted after transcription.

**State variables in ContentView:**
- `isRecording`, `isTranscribing` — drive UI and status bar updates
- `isUsingAzure` — provider toggle, persisted in `UserDefaults`
- `apiKey`, `serviceURL` — loaded from Keychain / UserDefaults based on provider
- `showSettings` — auto-shown when credentials are missing
- `showHistory` — toggles between recorder view and history view

## Error Handling

All `TranscriptionError` cases are caught in `stopRecording()` and both:
1. Displayed as `errorMessage` in the UI
2. Typed into the active app via `KeyboardManager.typeText(errorMessage!)`

## Tests

No dedicated tests for UI views.

## Related Pages

- [[wiki/architecture/overview]]
- [[wiki/flows/record-transcribe-type]]
- [[wiki/flows/provider-configuration]]
