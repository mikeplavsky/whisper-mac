# Whisperer

Whisperer is a macOS menu-bar application that converts speech to text using OpenAI's Whisper API. Hold the Globe key to record your voice, release it, and the transcribed text is typed directly into whichever app you're using. It supports both OpenAI and Azure OpenAI backends.

## Architecture

The app is built as a single-target SwiftUI application that runs as an [[wiki/features/menu-bar|accessory app]] (no Dock icon) with a [[wiki/modules/app-shell|floating window]] that persists across Spaces. The [[wiki/architecture/overview|architecture]] centers on [[wiki/modules/ui|ContentView]] as the orchestrator: it receives Globe key events from [[wiki/modules/input-monitoring|KeyboardMonitor]], manages audio recording, delegates to [[wiki/modules/transcription|TranscriptionService]] for API calls, and dispatches results to [[wiki/modules/text-injection|KeyboardManager]] for injection into the active app. State feedback flows through [[wiki/modules/status-bar|StatusBarManager]] which updates the menu bar icon. API keys are stored securely via [[wiki/modules/credentials|KeychainManager]].

## Features

Whisperer's core loop is [[wiki/features/voice-recording|voice recording]] → [[wiki/features/transcription|transcription]] → [[wiki/features/text-injection|text injection]], triggered entirely by the Globe key. Users configure their backend through [[wiki/features/provider-switching|provider switching]] between OpenAI and Azure. All transcriptions are persisted in [[wiki/features/transcription-history|transcription history]] backed by SwiftData. The [[wiki/features/menu-bar|menu bar integration]] provides always-on status feedback, and [[wiki/features/credential-management|credential management]] handles secure API key storage with Keychain.

## Quick Reference

- [[wiki/code-index/entry-points]] — Where execution begins
- [[wiki/code-index/important-files]] — Key files at a glance
- [[wiki/onboarding/first-day-guide]] — Start here if you're new
- [[wiki/architecture/overview]] — System design and component diagram

## Modules

The codebase is organized into seven logical modules, all within the `whisperer/` directory. [[wiki/modules/app-shell|App Shell]] handles the application lifecycle and floating-window behavior. [[wiki/modules/ui|UI]] contains `ContentView` (the central orchestrator) and [[wiki/modules/ui|HistoryView]] for browsing past transcriptions. [[wiki/modules/transcription|Transcription]] provides the Whisper API client and SwiftData model. [[wiki/modules/input-monitoring|Input Monitoring]] detects Globe key events system-wide. [[wiki/modules/text-injection|Text Injection]] simulates keystrokes via CGEvent. [[wiki/modules/status-bar|Status Bar]] manages the menu bar icon and menu. [[wiki/modules/credentials|Credentials]] wraps the macOS Keychain.
