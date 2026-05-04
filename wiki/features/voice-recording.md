<!-- wiki:sources: whisperer/KeyboardMonitor.swift, whisperer/ContentView.swift -->

# Voice Recording

## What It Does

Lets the user record audio by holding the Globe key. Audio is captured as an M4A file and handed off to the transcription pipeline when the key is released.

## User Journey

1. User holds the Globe key
2. `KeyboardMonitor` fires `onGlobeKeyPress(true, _)` → `ContentView` sets `isRecording = true`
3. `AVAudioRecorder` starts writing to a temp M4A file (16kHz, mono, AAC)
4. Status bar icon changes to `mic.fill`
5. User releases the Globe key
6. `KeyboardMonitor` fires `onGlobeKeyPress(false, _)` → `ContentView` sets `isRecording = false`
7. Recording stops, audio file URL is passed to the transcription flow

## Implementation

| Component | File | Role |
|-----------|------|------|
| Input Monitoring | [[whisperer/KeyboardMonitor.swift\|KeyboardMonitor.swift]] | Detects Globe key press/release via global `flagsChanged` monitor |
| Recording Logic | [[whisperer/ContentView.swift\|ContentView.swift]] | `startRecording()` creates `AVAudioRecorder`; `stopRecording()` stops it and triggers transcription |
| Status Feedback | [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] | `setRecording(true/false)` updates menu bar icon |

Key modules: [[wiki/modules/input-monitoring]], [[wiki/modules/ui]], [[wiki/modules/status-bar]]

## Architecture Decisions

- **Push-to-talk via Globe key**: The Globe key was chosen because it's a modifier key that doesn't produce visible output, avoids conflicts with standard shortcuts, and is physically accessible on all modern Mac keyboards. See [[wiki/architecture/overview#Key Design Decisions]].
- **Temp file recording**: Audio is recorded to a UUID-named temp file rather than kept in memory. This avoids memory pressure for long recordings and simplifies the multipart upload. The file is deleted after transcription completes (or fails).

## Flow

See [[wiki/flows/record-transcribe-type]] for the full sequence diagram.

## Prerequisites

- Microphone permission must be granted (checked on appear, requested via button)
- API key and service URL must be configured
- Input Monitoring permission must be enabled in System Settings
