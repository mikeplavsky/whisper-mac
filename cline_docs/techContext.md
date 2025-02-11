# Technical Context: Whisperer

## Technologies Used

### Core Technologies
1. **Swift & SwiftUI**
   - Language: Swift 5
   - UI Framework: SwiftUI
   - Target Platform: macOS
   - Minimum Version: Not specified in code

2. **Apple Frameworks**
   - AppKit: System integration and window management
   - AVFoundation: Audio recording and handling
   - Carbon.HIToolbox: Keyboard input monitoring
   - Foundation: Core functionality

3. **External APIs**
   - Transcription Services:
     - OpenAI Whisper API: Primary transcription service
     - Azure OpenAI API: Alternative transcription service
     - Provider switching via UI toggle
   - Text Proofreading:
     - OpenAI GPT-4: Text improvement (OpenAI only)
     - Azure support planned for future
   - API Versions:
     - OpenAI: Latest stable
     - Azure: 2024-02-01-preview

### Development Tools
1. **Xcode**
   - Project structure
   - Build system
   - Asset management
   - Testing framework

2. **Version Control**
   - Git (indicated by .gitignore presence)

## Development Setup

### Project Structure
```
whisperer.xcodeproj/
├── project.pbxproj
├── project.xcworkspace/
└── xcuserdata/

whisperer/
├── Source Files
├── Assets.xcassets/
└── Preview Content/

whispererTests/
whispererUITests/
```

### Build Configuration
- Target: macOS
- Architecture: Universal (Apple Silicon/Intel)
- Build System: Xcode default
- Output: Native macOS application

### Dependencies
- No external package dependencies (CocoaPods/SPM)
- Relies on built-in frameworks
- OpenAI API access required
- Azure OpenAI API access optional

## Technical Constraints

### System Requirements
1. **Hardware**
   - Microphone access required
   - Keyboard with Globe key
   - Internet connection for API calls

2. **Software**
   - macOS (version requirements not specified)
   - Accessibility permissions needed
   - Input monitoring permissions required

### API Requirements
1. **OpenAI API**
   - Valid API key required
   - Rate limits apply
   - Network connectivity needed
   - Used for:
     - Whisper API (transcription when OpenAI selected)
     - GPT-4 API (proofreading always)

2. **Azure OpenAI API**
   - Valid API key required
   - Valid endpoint URL required
   - Rate limits apply
   - Network connectivity needed
   - Used for:
     - Whisper deployment (transcription when Azure selected)
     - Future: GPT-4 deployment for proofreading

### Configuration Management
1. **UserDefaults Keys**
   - OPENAI_API_KEY: OpenAI authentication
   - AZURE_OPENAI_API_KEY: Azure authentication
   - AZURE_OPENAI_ENDPOINT: Azure service endpoint
   - TRANSCRIPTION_SERVICE_URL: Current transcription endpoint
   - IS_USING_AZURE: Provider toggle state
   - PROOFREAD_SYSTEM_MESSAGE: Proofreading prompt

### Performance Considerations
1. **Audio Processing**
   - Real-time recording
   - File size limitations
   - Processing delays

2. **Network**
   - API response times
   - Timeout handling
   - Error recovery
   - Provider-specific error handling

3. **Memory**
   - Audio buffer management
   - Temporary file handling

### Security Requirements
1. **API Key Management**
   - Secure storage in UserDefaults
   - Private input field
   - Clear key option
   - Separate keys for each provider

2. **Permissions**
   - Microphone access
   - Accessibility
   - Input monitoring
   - File system access

## Development Guidelines

### Code Style
- Swift standard naming conventions
- SwiftUI view structure patterns
- Async/await for concurrency
- Error handling patterns

### Testing
- Unit test targets configured
- UI test targets configured
- Test files structure in place

### Documentation
- Code comments where needed
- Function documentation
- Error descriptions
- User-facing messages
- Provider configuration guides

### Deployment
- App bundling
- Resource management
- Permission handling
- Error reporting
