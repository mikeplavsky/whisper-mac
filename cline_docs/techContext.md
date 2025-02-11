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
     - OpenAI Whisper API: Audio transcription
     - Azure OpenAI API: Alternative transcription service
   - OpenAI GPT-4: Text proofreading
   - API Versions:
     - OpenAI: Latest stable
     - Azure: 2024-06-01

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
   - Whisper API access
   - GPT-4 API access

2. **Azure OpenAI API**
   - Valid API key required
   - Valid endpoint URL required
   - Rate limits apply
   - Network connectivity needed
   - Whisper deployment access

### Performance Considerations
1. **Audio Processing**
   - Real-time recording
   - File size limitations
   - Processing delays

2. **Network**
   - API response times
   - Timeout handling
   - Error recovery

3. **Memory**
   - Audio buffer management
   - Temporary file handling

### Security Requirements
1. **API Key Management**
   - Secure storage in UserDefaults
   - Private input field
   - Clear key option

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

### Deployment
- App bundling
- Resource management
- Permission handling
- Error reporting
