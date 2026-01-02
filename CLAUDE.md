# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

This is a native macOS SwiftUI application built with Xcode.

```bash
# Build from command line
xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug build

# Run tests (uses Swift Testing framework)
xcodebuild -project whisperer.xcodeproj -scheme whisperer test

# Clean build
xcodebuild -project whisperer.xcodeproj -scheme whisperer clean
```

For development, open `whisperer.xcodeproj` in Xcode and use Cmd+B to build, Cmd+R to run.

## Architecture Overview

Whisperer is a macOS menu bar application for voice-to-text transcription using OpenAI Whisper API (or Azure OpenAI). It operates as a floating window with system tray integration.

### Core Components

**App Entry & Window Management** (`whispererApp.swift`)
- Configures as accessory app (no dock icon)
- Creates floating window that persists across spaces
- Window hides instead of closing

**Main View** (`ContentView.swift`)
- Central state management for recording, transcription, and settings
- Provider switching between OpenAI and Azure
- Coordinates all services

**Services Layer:**
- `TranscriptionService.swift` - Whisper API integration with automatic OpenAI/Azure provider detection based on URL patterns
- `CompletionService.swift` - GPT-4 proofreading (OpenAI only, hardcoded endpoint)
- `StatusBarManager.swift` - Menu bar icon and menu management (singleton pattern)
- `KeyboardMonitor.swift` - Global keyboard event monitoring for Globe key
- `KeyboardManager.swift` - Simulates keystrokes to type text into active app
- `InputLanguageManager.swift` - Detects current input language (English/Russian)

### Data Flow

1. Globe key press detected → `KeyboardMonitor`
2. Recording starts → `AVAudioRecorder` (M4A format, 16kHz, mono)
3. Globe key release → Audio sent to `TranscriptionService`
4. Optional proofreading via `CompletionService` (Control+Globe)
5. Result typed into active app via `KeyboardManager`

### Provider Detection

`TranscriptionService` auto-detects provider from URL:
- URLs containing "openai.com" → Bearer token auth
- URLs containing "azure" → api-key header auth

### UserDefaults Keys

- `OPENAI_API_KEY` - OpenAI authentication
- `AZURE_OPENAI_API_KEY` - Azure authentication
- `AZURE_OPENAI_ENDPOINT` - Azure service endpoint
- `TRANSCRIPTION_SERVICE_URL` - Current transcription endpoint
- `IS_USING_AZURE` - Provider toggle state
- `PROOFREAD_SYSTEM_MESSAGE` - Custom proofreading prompt

## Required Permissions

The app requires:
- Microphone access (for audio recording)
- Accessibility permissions (for input monitoring and text injection)
- Input monitoring (for Globe key detection)

## Usage

- Hold Globe key: Start recording
- Release Globe key: Transcribe and type
- Hold Control+Globe: Enable proofreading mode (uses GPT-4 to improve text)
