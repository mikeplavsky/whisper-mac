# Product Context: Whisperer

## Purpose
Whisperer is a macOS application designed to provide seamless voice-to-text transcription with optional proofreading capabilities. It aims to make voice input more accessible and accurate across any application by integrating directly with the system's text input.

## Problems Solved
1. **Universal Voice Input**: Enables voice-to-text input in any application without requiring specific app integration
2. **Text Quality**: Offers optional proofreading to improve the quality and correctness of transcribed text
3. **Accessibility**: Makes voice input more accessible through global keyboard shortcuts
4. **Non-intrusive Design**: Operates from the system tray with a floating window interface that stays out of the way

## How It Works
1. **Activation**:
   - Press and hold the Globe key to start recording
   - Hold Control + Globe for proofreading mode
   - Release to stop recording and process

2. **Processing**:
   - Audio is recorded and sent to OpenAI's Whisper API
   - The transcription model auto-detects the spoken language
   - Optional proofreading through GPT-4 if enabled

3. **Output**:
   - Transcribed text is automatically typed into the active application
   - Error messages are displayed if issues occur
   - Status is shown in system tray icon

## User Experience
- **Simple Interface**: Minimal UI with clear status indicators
- **System Tray Integration**: Easy access to controls and settings
- **Global Shortcuts**: Works anywhere in the system
- **Visual Feedback**: Status icons indicate recording/processing state
- **Configuration**: API key and proofreading prompt can be customized

## Key Features
1. Real-time voice recording
2. OpenAI Whisper integration
3. Optional GPT-4 proofreading
4. System-wide text input
5. Status bar controls
6. Floating window interface
7. Customizable proofreading prompt
