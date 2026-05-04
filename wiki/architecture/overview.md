<!-- wiki:sources: whisperer/whispererApp.swift, whisperer/ContentView.swift, whisperer/TranscriptionService.swift, whisperer/KeyboardMonitor.swift, whisperer/KeyboardManager.swift, whisperer/StatusBarManager.swift, whisperer/KeychainManager.swift -->

# Architecture Overview

## System Context

Whisperer is a native macOS menu-bar application that converts speech to text. It runs as an accessory app (no Dock icon), presents a small floating window, and interacts with the system through three privileged channels: microphone recording, global keyboard monitoring, and accessibility-based text injection. The only external dependency is the OpenAI / Azure OpenAI Whisper API.

## Component Diagram

```mermaid
graph TD
    subgraph macOS System
        Globe[Globe Key Events]
        Mic[Microphone]
        ActiveApp[Active Application]
        Keychain[macOS Keychain]
        MenuBar[Menu Bar]
    end

    subgraph Whisperer
        KM[KeyboardMonitor]
        CV[ContentView]
        AR[AVAudioRecorder]
        TS[TranscriptionService]
        KB[KeyboardManager]
        SB[StatusBarManager]
        KC[KeychainManager]
        SD[(SwiftData Store)]
    end

    subgraph External
        API[Whisper API<br>OpenAI / Azure]
    end

    Globe -->|flagsChanged| KM
    KM -->|onGlobeKeyPress| CV
    CV -->|start/stop| AR
    Mic -->|audio| AR
    CV -->|transcribe| TS
    TS -->|HTTP POST| API
    API -->|JSON| TS
    TS -->|text| CV
    CV -->|typeText| KB
    KB -->|CGEvent| ActiveApp
    CV -->|state| SB
    SB -->|icon| MenuBar
    CV -->|read/write| KC
    KC -->|SecItem| Keychain
    CV -->|insert| SD
```

## Targets / Build Artifacts

Single macOS app target: `whisperer.app`. Built with Xcode, no SPM dependencies, no extensions.

## Component Map

| Component | Directory | Responsibility |
|-----------|-----------|---------------|
| [[wiki/modules/app-shell\|App Shell]] | `whisperer/` | App lifecycle, floating window, hide-on-close |
| [[wiki/modules/transcription\|Transcription]] | `whisperer/` | Whisper API client, provider detection, data model |
| [[wiki/modules/input-monitoring\|Input Monitoring]] | `whisperer/` | Globe key detection via global event monitor |
| [[wiki/modules/text-injection\|Text Injection]] | `whisperer/` | CGEvent-based keystroke simulation |
| [[wiki/modules/status-bar\|Status Bar]] | `whisperer/` | Menu bar icon and context menu |
| [[wiki/modules/credentials\|Credentials]] | `whisperer/` | Keychain CRUD, UserDefaults migration |
| [[wiki/modules/ui\|UI]] | `whisperer/` | SwiftUI views, recording orchestration, history |

## Key Design Decisions

- **Menu-bar-only app**: The app sets `.accessory` activation policy to stay out of the Dock and Cmd+Tab. This fits the "always available, never in the way" usage pattern. Supports [[wiki/features/menu-bar]].

- **Floating window across Spaces**: `.floating` level + `.canJoinAllSpaces` keeps the window accessible regardless of which Space the user is on. Supports [[wiki/features/menu-bar]].

- **Hide-on-close via delegate proxy**: `WindowDelegateProxy` intercepts the close button to preserve the window instead of destroying it. This avoids re-creating the SwiftUI view hierarchy and losing transient state. Supports [[wiki/features/menu-bar]].

- **Push-to-talk with Globe key**: The Globe key is a modifier that doesn't produce visible output, making it ideal for a push-to-talk trigger. It's detected via `NSEvent.addGlobalMonitorForEvents` which requires Input Monitoring permission. Supports [[wiki/features/voice-recording]].

- **URL-based provider detection**: `TranscriptionService` determines auth headers from URL patterns rather than accepting a provider parameter. This decouples the service from UI state and makes it testable with just a URL string. Supports [[wiki/features/provider-switching]].

- **Per-character text injection via CGEvent**: Text is typed character-by-character using Unicode-overridden CGEvents rather than clipboard paste. This avoids overwriting the clipboard and works with any text field, at the cost of speed. Supports [[wiki/features/text-injection]].

- **No app sandbox**: The entitlements file sets `com.apple.security.app-sandbox` to `false`. The app needs unsandboxed access for global keyboard monitoring, CGEvent posting, and Keychain access without sandbox container restrictions.

- **SwiftData for history**: Uses SwiftData `@Model` and `@Query` for transcription persistence. The store lives in `~/Library/Application Support/{bundleID}/` to survive app updates. Supports [[wiki/features/transcription-history]].

## External Dependencies

- **OpenAI Whisper API** — `POST /v1/audio/transcriptions` with model `gpt-4o-transcribe`
- **Azure OpenAI** — same endpoint pattern, different auth header (`api-key` instead of `Bearer`)
- **macOS Frameworks**: SwiftUI, SwiftData, AVFoundation, AppKit, Security (Keychain), Carbon.HIToolbox
