<!-- wiki:sources: whisperer/TranscriptionService.swift, whisperer/TranscriptionRecord.swift -->

# Transcription

## Responsibility

Handles speech-to-text conversion by sending recorded audio to the OpenAI Whisper API (or Azure OpenAI equivalent). Also defines the SwiftData model for persisting transcription history.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] | HTTP client: builds multipart requests, sends audio, parses JSON response |
| [[whisperer/TranscriptionRecord.swift\|TranscriptionRecord.swift]] | `@Model` class for SwiftData persistence of transcription text + metadata |

## Public Interfaces

- **`TranscriptionConfig`** — value type holding `url`, `apiKey`, and `timeout` (default 10s).
- **`Provider`** — enum (`.openAI`, `.azure`) with `detect(from:)` that inspects the URL for `"openai.com"` or `"azure"`.
- **`TranscriptionService`** — main class. `transcribe(audioFileURL:) async throws -> String` sends audio and returns the transcribed text. `makeMultipartBody(audioFileURL:boundary:) throws -> Data` is `internal` visibility (used in tests).
- **`TranscriptionError`** — enum with cases: `invalidAPIKey`, `invalidResponse`, `networkError(Error)`, `serverError(String)`, `timeout`.
- **`TranscriptionResponse`** — `Codable` struct with a single `text` field.
- **`TranscriptionRecord`** — SwiftData `@Model` with `text: String`, `createdAt: Date`, `durationSeconds: TimeInterval`.

## Features Supported

This module implements:
- [[wiki/features/transcription]] — the core Whisper API integration
- [[wiki/features/provider-switching]] — `Provider.detect(from:)` auto-selects auth headers
- [[wiki/features/transcription-history]] — `TranscriptionRecord` is the persistence model

## Dependencies

- `Foundation`, `AppKit` (system frameworks)
- No internal module dependencies — this is a leaf service

## Used By

- [[wiki/modules/ui]] — `ContentView.stopRecording()` creates a `TranscriptionService` and calls `transcribe`

## Data Structures

**Multipart body layout:**
1. `file` — audio data with detected MIME type (`audio/m4a`, `audio/wav`, `audio/mpeg`)
2. `model` — hardcoded to `"gpt-4o-transcribe"`
3. `language` — hardcoded to `"en"` via `TranscriptionService.transcriptionLanguage`

**Provider-based auth:**
- `.openAI` → `Authorization: Bearer {key}`
- `.azure` → `api-key: {key}`

**Timeout:** implemented via `withTimeout(seconds:operation:)`, a free function that races the network call against a `Task.sleep`. The losing task is cancelled.

## Error Handling

- HTTP 401 → `TranscriptionError.invalidAPIKey`
- HTTP non-2xx → `TranscriptionError.serverError` with response body
- `TimeoutError` → `TranscriptionError.timeout`
- Any other error → `TranscriptionError.networkError`

All errors are caught in `ContentView.stopRecording()` and both displayed in the UI and typed into the active app via `KeyboardManager`.

## Tests

| Test | Description | Status |
|------|-------------|--------|
| `detectsOpenAIFromURL` | Verifies `Provider.detect` returns `.openAI` for `api.openai.com` URLs | Pass |
| `detectsAzureFromURL` | Verifies `.azure` for `*.azure.com` URLs | Pass |
| `detectsAzureCognitiveServices` | Verifies `.azure` for `cognitiveservices.azure.com` URLs | Pass |
| `defaultsToOpenAIForUnknownURL` | Verifies `.openAI` fallback for unrecognized URLs | Pass |
| `multipartBodyAlwaysSpecifiesEnglishLanguage` | Verifies multipart body contains `language=en`, model, file fields | Pass |

## Related Pages

- [[wiki/architecture/overview]]
- [[wiki/flows/record-transcribe-type]]
