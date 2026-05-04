<!-- wiki:sources: whisperer/ContentView.swift, whisperer/whispererApp.swift -->

# Features

Whisperer's core feature is [[wiki/features/voice-recording|voice recording]] triggered by the Globe key, which feeds into [[wiki/features/transcription|speech-to-text transcription]] via the Whisper API, and the result is automatically injected into the active application through [[wiki/features/text-injection|text injection]]. Users can choose between OpenAI and Azure backends via [[wiki/features/provider-switching|provider switching]], and all transcriptions are saved for later access in the [[wiki/features/transcription-history|transcription history]]. The app lives in the [[wiki/features/menu-bar|menu bar]] as a status icon, and API keys are stored securely through [[wiki/features/credential-management|credential management]] in the macOS Keychain.

## Feature Inventory

| Feature | Status | Key Module(s) |
|---------|--------|---------------|
| [[wiki/features/voice-recording]] | Complete | [[wiki/modules/input-monitoring]], [[wiki/modules/ui]] |
| [[wiki/features/transcription]] | Complete | [[wiki/modules/transcription]] |
| [[wiki/features/text-injection]] | Complete | [[wiki/modules/text-injection]] |
| [[wiki/features/provider-switching]] | Complete | [[wiki/modules/transcription]], [[wiki/modules/ui]] |
| [[wiki/features/transcription-history]] | Complete | [[wiki/modules/transcription]], [[wiki/modules/ui]] |
| [[wiki/features/menu-bar]] | Complete | [[wiki/modules/status-bar]], [[wiki/modules/app-shell]] |
| [[wiki/features/credential-management]] | Complete | [[wiki/modules/credentials]], [[wiki/modules/ui]] |
