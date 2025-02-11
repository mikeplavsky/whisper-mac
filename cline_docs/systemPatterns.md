# System Patterns: Whisperer

## Architecture Overview
The application follows a modular architecture with clear separation of concerns:

### Core Components
1. **Main App (whispererApp.swift)**
   - Entry point for the application
   - Window management and configuration
   - AppDelegate setup for system-level integration

2. **UI Layer (ContentView.swift)**
   - SwiftUI-based user interface
   - State management for recording and transcription
   - Error handling and user feedback
   - Settings management
   - Provider switching interface

3. **Services Layer**
   - TranscriptionService: Handles audio transcription via OpenAI/Azure API
   - CompletionService: Manages proofreading via OpenAI GPT-4
   - StatusBarManager: Controls system tray integration
   - KeyboardManager: Handles system-wide text input
   - KeyboardMonitor: Manages global keyboard event monitoring
   - InputLanguageManager: Handles language detection

## Design Patterns

### 1. MVVM Architecture
- View: SwiftUI views in ContentView
- ViewModel: State management in ContentView
- Model: Service layer components

### 2. Dependency Injection
- Services are initialized and injected where needed
- Allows for better testability and modularity

### 3. Observer Pattern
- KeyboardMonitor uses event monitoring for keyboard events
- StatusBarManager observes application state
- SwiftUI's @State for reactive UI updates

### 4. Singleton Pattern
- StatusBarManager for system tray
- InputLanguageManager for language detection

### 5. Delegate Pattern
- AppDelegate for application lifecycle
- Window delegate for window management

### 6. Strategy Pattern
- Provider-based authentication strategy
- Different auth headers based on provider type
- Extensible for additional providers

## Data Flow
1. **Input Flow**
   - Keyboard event → KeyboardMonitor
   - KeyboardMonitor → ContentView
   - ContentView → Audio Recording
   - Audio → TranscriptionService
   - TranscriptionService → CompletionService (if proofreading)
   - Result → KeyboardManager

2. **State Management Flow**
   - ContentView maintains primary state
   - StatusBarManager reflects system state
   - UserDefaults for persistent settings
   - Provider state management via toggle

## Error Handling
- Custom error types for each service
- Comprehensive error messages
- User-friendly error display
- Graceful degradation
- Provider-specific error handling

## Technical Decisions

### 1. API Integration
- Provider Switching Mechanism
  - UI toggle for OpenAI/Azure selection
  - Separate credential storage for each provider
  - Automatic endpoint configuration
  - Service-specific authentication
  - CompletionService remains OpenAI-only

- Smart provider detection
  - URL pattern-based provider identification
  - Automatic authentication header selection
  - Supports OpenAI and Azure endpoints
  - Extensible for future providers

- Provider-specific handling
  - OpenAI: Bearer token auth for openai.com URLs
  - Azure: api-key header for azure URLs
  - Default to OpenAI for unknown patterns

- REST-based communication
  - Multipart form data for audio
  - JSON for chat completions
  - Timeout handling
  - Error categorization

### 2. Configuration Management
- UserDefaults Keys
  - OPENAI_API_KEY: OpenAI authentication
  - AZURE_OPENAI_API_KEY: Azure authentication
  - AZURE_OPENAI_ENDPOINT: Azure service endpoint
  - TRANSCRIPTION_SERVICE_URL: Current transcription endpoint
  - IS_USING_AZURE: Provider toggle state
  - PROOFREAD_SYSTEM_MESSAGE: Proofreading prompt

### 3. Audio Handling
- AVFoundation for recording
- M4A format for audio
- 16kHz sample rate
- Single channel audio

### 4. Security
- API key storage in UserDefaults
- Service URL persistence
- Secure text field for API key input
- Privacy-sensitive data handling
- URL validation and sanitization
- Separate credential management per provider

### 5. Performance
- Asynchronous operations
- Timeout mechanisms
- Resource cleanup
- Memory management
- Provider-specific optimizations

## Code Organization
```
whisperer/
├── App Entry
│   └── whispererApp.swift
├── Views
│   └── ContentView.swift
├── Services
│   ├── TranscriptionService.swift
│   ├── CompletionService.swift
│   └── StatusBarManager.swift
├── Input Handling
│   ├── KeyboardManager.swift
│   ├── KeyboardMonitor.swift
│   └── InputLanguageManager.swift
└── Resources
    └── Assets.xcassets
