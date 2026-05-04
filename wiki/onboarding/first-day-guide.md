# First Day Guide

## What Is This?

Whisperer is a macOS menu-bar app that lets you dictate text by holding the Globe key. It records your voice, sends the audio to OpenAI's Whisper API (or Azure OpenAI), and types the transcribed text into whatever app you're using — as if you typed it yourself.

## Get It Running

1. Open `whisperer.xcodeproj` in Xcode
2. Build and run (Cmd+R)
3. Grant permissions when prompted:
   - **Microphone** — for audio recording
   - **Input Monitoring** (System Settings > Privacy & Security) — for Globe key detection
   - **Accessibility** (System Settings > Privacy & Security) — for text injection
4. Enter your OpenAI API key and service URL in the settings form
5. Hold the Globe key to record, release to transcribe

From the command line:
```bash
xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug build
```

## Where to Start Reading

1. Start with [[wiki/HOME]] for the big picture
2. Read [[wiki/architecture/overview]] for how things connect
3. Browse [[wiki/features/overview]] to see what the system does
4. Pick a feature and follow its links into the code

## Key Concepts

- **Globe key as push-to-talk**: The Globe key (key code 0x3F) is a modifier key that doesn't produce visible output. Holding it starts recording; releasing stops and triggers transcription.
- **Floating accessory window**: The app runs without a Dock icon. Its window floats above other windows and persists across Spaces. Closing it hides rather than destroys.
- **Provider detection from URL**: The transcription service figures out whether to use OpenAI or Azure auth headers by inspecting the service URL string.
- **CGEvent text injection**: Transcribed text is typed character-by-character using synthetic keyboard events, not clipboard paste.
- **Keychain for secrets**: API keys are stored in the macOS Keychain, not UserDefaults. Legacy UserDefaults entries are migrated automatically.

## Common Tasks

| Task | Where to Look |
|------|--------------|
| Change the transcription model | [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] — `makeMultipartBody`, hardcoded `"gpt-4o-transcribe"` |
| Change the transcription language | [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] — `transcriptionLanguage` static property |
| Add a new provider | [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] — add a case to `Provider` enum and update `detect(from:)` |
| Modify the floating window behavior | [[whisperer/whispererApp.swift\|whispererApp.swift]] — `configureMainWindow` in `AppDelegate` |
| Change the recording format | [[whisperer/ContentView.swift\|ContentView.swift]] — `startRecording()` audio settings dictionary |
| Add a menu bar item | [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] — `setupMenu()` |
| Run tests | `xcodebuild -project whisperer.xcodeproj -scheme whisperer test` |
