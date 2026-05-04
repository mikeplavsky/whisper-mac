<!-- wiki:sources: whisperer/KeyboardMonitor.swift, whisperer/ContentView.swift, whisperer/TranscriptionService.swift, whisperer/KeyboardManager.swift, whisperer/StatusBarManager.swift, whisperer/TranscriptionRecord.swift -->

# Record → Transcribe → Type

## Purpose

The primary end-to-end flow: the user holds Globe key to record, releases to transcribe, and the result is typed into the active app.

Supports: [[wiki/features/voice-recording]], [[wiki/features/transcription]], [[wiki/features/text-injection]]

## Entry Points

- [[whisperer/KeyboardMonitor.swift|KeyboardMonitor.swift]]: global `flagsChanged` event monitor fires when Globe key (0x3F) state changes

## Sequence Diagram

```mermaid
sequenceDiagram
    participant User
    participant KM as KeyboardMonitor
    participant CV as ContentView
    participant AR as AVAudioRecorder
    participant SB as StatusBarManager
    participant TS as TranscriptionService
    participant API as Whisper API
    participant KB as KeyboardManager
    participant SD as SwiftData

    User->>KM: Hold Globe key
    KM->>CV: onGlobeKeyPress(true, isControl)
    CV->>AR: startRecording() → temp .m4a file
    CV->>SB: setRecording(true) → mic.fill icon

    User->>KM: Release Globe key
    KM->>CV: onGlobeKeyPress(false, isControl)
    CV->>AR: stop()
    CV->>SB: setRecording(false)
    CV->>SB: setTranscribing(true) → pencil icon
    CV->>TS: transcribe(audioFileURL)
    TS->>TS: detect provider from URL
    TS->>TS: build multipart body (file + model + language)
    TS->>API: POST multipart/form-data
    API-->>TS: {"text": "..."}
    TS-->>CV: transcription text
    CV->>KB: typeText(transcription)
    KB->>User: synthetic keystrokes in active app
    CV->>SD: insert TranscriptionRecord
    CV->>SB: setTranscribing(false) → waveform icon
    Note over CV: delete temp audio file
```

## Step-by-Step Execution

1. **Globe key press** — [[whisperer/KeyboardMonitor.swift|KeyboardMonitor.swift]]:`onGlobeKeyPress`: global monitor detects `keyCode == 0x3F`, polls `CGEventSource.keyState` to confirm pressed state, fires callback with `(true, isControlPressed)`
2. **Guard check** — [[whisperer/ContentView.swift|ContentView.swift]]:`setupKeyboardMonitor`: verifies `microphonePermissionGranted`, `apiKey` non-empty, `serviceURL` non-empty
3. **Start recording** — [[whisperer/ContentView.swift|ContentView.swift]]:`startRecording()`: creates `AVAudioRecorder` with M4A/16kHz/mono settings, writes to temp directory
4. **Status bar update** — [[whisperer/StatusBarManager.swift|StatusBarManager.swift]]:`setRecording(true)`: icon changes to `mic.fill`
5. **Globe key release** — same path as step 1, but `isGlobePressed` is now `false`
6. **Stop recording** — [[whisperer/ContentView.swift|ContentView.swift]]:`stopRecording()`: captures `currentTime` as duration, calls `audioRecorder.stop()`
7. **Create service** — [[whisperer/ContentView.swift|ContentView.swift]]:`stopRecording()`: creates `TranscriptionService(config:)` with current `serviceURL` and `apiKey`
8. **Transcribe** — [[whisperer/TranscriptionService.swift|TranscriptionService.swift]]:`transcribe(audioFileURL:)`: builds multipart body, detects provider, sets auth header, POSTs to API
9. **Timeout race** — `withTimeout(seconds: 10)`: network call races against `Task.sleep(10s)`; loser is cancelled
10. **Parse response** — JSON-decoded into `TranscriptionResponse.text`
11. **Type result** — [[whisperer/KeyboardManager.swift|KeyboardManager.swift]]:`typeText()`: 100ms delay, then character-by-character CGEvent injection
12. **Persist** — [[whisperer/ContentView.swift|ContentView.swift]]: inserts `TranscriptionRecord(text:durationSeconds:)` into SwiftData `modelContext`
13. **Cleanup** — temp audio file deleted in `defer` block; `setTranscribing(false)` restores waveform icon

## Important Files

| File | Role in Flow |
|------|-------------|
| [[whisperer/KeyboardMonitor.swift\|KeyboardMonitor.swift]] | Triggers the flow on Globe key events |
| [[whisperer/ContentView.swift\|ContentView.swift]] | Orchestrates recording, transcription, and result handling |
| [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] | HTTP client for Whisper API |
| [[whisperer/KeyboardManager.swift\|KeyboardManager.swift]] | Types the result into the active app |
| [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] | Visual state feedback in menu bar |
| [[whisperer/TranscriptionRecord.swift\|TranscriptionRecord.swift]] | SwiftData model for persistence |

## Data and State

- **Audio file**: M4A in temp directory, UUID filename, deleted after use
- **Duration**: captured from `AVAudioRecorder.currentTime` at stop time
- **Transcription text**: passed from API response → displayed in UI → typed into active app → persisted in SwiftData
- **State flags**: `isRecording` and `isTranscribing` drive both UI updates and status bar icon changes

## Error Paths

| Step | Error | Handling |
|------|-------|----------|
| Recording start | `AVAudioRecorder` init fails | `errorMessage` set, recording state reset |
| No recording URL | `audioRecorder.url` is nil | `errorMessage` set |
| Missing API key | `apiKey.isEmpty` | `errorMessage` set |
| Missing service URL | `serviceURL.isEmpty` | `errorMessage` set |
| HTTP 401 | `TranscriptionError.invalidAPIKey` | Error typed into active app |
| HTTP non-2xx | `TranscriptionError.serverError` | Error typed into active app |
| Timeout (10s) | `TranscriptionError.timeout` | Error typed into active app |
| Network failure | `TranscriptionError.networkError` | Error typed into active app |

## Related Pages

- [[wiki/features/voice-recording]]
- [[wiki/features/transcription]]
- [[wiki/features/text-injection]]
- [[wiki/modules/ui]]
- [[wiki/modules/transcription]]
