<!-- wiki:sources: whisperer/TranscriptionService.swift, whisperer/ContentView.swift -->

# Speech-to-Text Transcription

## What It Does

Sends recorded audio to the OpenAI Whisper API (or Azure OpenAI equivalent) and receives text back. The transcription is always requested in English.

## User Journey

1. User releases the Globe key (recording stops)
2. A spinner appears: "Transcribing..."
3. Status bar icon changes to `pencil`
4. Audio is uploaded as a multipart POST to the configured endpoint
5. The API returns JSON with a `text` field
6. The transcribed text is displayed in the app and typed into the active application

## Implementation

| Component | File | Role |
|-----------|------|------|
| API Client | [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] | Builds multipart body, sends request, parses response |
| Orchestration | [[whisperer/ContentView.swift\|ContentView.swift]] | Creates `TranscriptionService` in `stopRecording()`, handles all error cases |

Key modules: [[wiki/modules/transcription]], [[wiki/modules/ui]]

## Architecture Decisions

- **Per-request service instances**: `ContentView.stopRecording()` creates a fresh `TranscriptionService` each time rather than holding a long-lived instance. This avoids stale config if the user changes provider settings between recordings.
- **Hardcoded model and language**: The model is `gpt-4o-transcribe` and language is `en`, set as constants. There's no UI to change these. Language was explicitly restored to English after an earlier refactor removed it.
- **Timeout via task racing**: The 10-second timeout is implemented by racing the network call against a `Task.sleep` in a `ThrowingTaskGroup`, rather than using `URLSessionConfiguration.timeoutIntervalForRequest`. This gives more predictable behavior when the server accepts the connection but is slow to respond.

## Flow

See [[wiki/flows/record-transcribe-type]] for the full sequence diagram.
