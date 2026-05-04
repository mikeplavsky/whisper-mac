<!-- wiki:sources: whisperer/HistoryView.swift, whisperer/TranscriptionRecord.swift, whisperer/ContentView.swift -->

# Transcription History

## What It Does

Persists every successful transcription with its timestamp and recording duration. Users can browse past transcriptions, view full text, copy to clipboard, and delete entries.

## User Journey

1. User clicks the clock icon in the top-right corner of the main view
2. A list of past transcriptions appears, sorted newest-first
3. Each row shows a 2-line text preview, relative date, and duration
4. Tapping a row opens a detail view with the full text
5. The "Copy" button copies the full text to the clipboard (shows "Copied" for 2 seconds)
6. Right-clicking a row shows a context menu with Copy and Delete options

## Implementation

| Component | File | Role |
|-----------|------|------|
| Data Model | [[whisperer/TranscriptionRecord.swift\|TranscriptionRecord.swift]] | SwiftData `@Model` with `text`, `createdAt`, `durationSeconds` |
| History UI | [[whisperer/HistoryView.swift\|HistoryView.swift]] | `HistoryView`, `TranscriptionDetailView`, `TranscriptionRowView` |
| Record Creation | [[whisperer/ContentView.swift\|ContentView.swift]] | Inserts a `TranscriptionRecord` after successful transcription |
| Persistence | [[whisperer/whispererApp.swift\|whispererApp.swift]] | `ModelContainer` configured with a store in Application Support |

Key modules: [[wiki/modules/transcription]], [[wiki/modules/ui]], [[wiki/modules/app-shell]]

## Architecture Decisions

- **SwiftData over Core Data**: Uses the modern SwiftData framework with `@Model` and `@Query` for minimal boilerplate. The store lives at `~/Library/Application Support/{bundleID}/TranscriptionHistory.store`.
- **Toggle-based navigation**: The main view uses a `showHistory` boolean to swap between the recorder view and history view, rather than NavigationStack. This keeps the UI simple for a small floating window.
- **Duration from AVAudioRecorder**: The recording duration is captured from `audioRecorder?.currentTime` at stop time and stored alongside the transcription text.

## Date Formatting

- Today: time only (e.g., "2:30 PM")
- Yesterday: "Yesterday, 2:30 PM"
- Older: abbreviated date + time (e.g., "Jan 4, 2025, 2:30 PM")

## Flow

Record creation happens at the end of [[wiki/flows/record-transcribe-type]].
