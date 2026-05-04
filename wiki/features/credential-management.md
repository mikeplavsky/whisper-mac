<!-- wiki:sources: whisperer/KeychainManager.swift, whisperer/ContentView.swift -->

# Credential Management

## What It Does

Stores API keys securely in the macOS Keychain. Supports separate keys for OpenAI and Azure providers, with automatic migration from an earlier `UserDefaults`-based storage.

## User Journey

1. On first launch (or after clearing keys), the settings form appears automatically
2. User enters the service URL and API key
3. Clicking "Save" stores the key in Keychain and the URL in UserDefaults
4. From the status bar menu, the user can clear all API keys (triggers the settings form again)
5. On app startup, if keys exist in UserDefaults (legacy), they are migrated to Keychain and removed from UserDefaults

## Implementation

| Component | File | Role |
|-----------|------|------|
| Keychain Wrapper | [[whisperer/KeychainManager.swift\|KeychainManager.swift]] | CRUD operations, migration logic |
| Settings UI | [[whisperer/ContentView.swift\|ContentView.swift]] | Input fields, save/clear logic |
| Clear Callback | [[whisperer/StatusBarManager.swift\|StatusBarManager.swift]] | Menu item triggers credential clearing |

Key modules: [[wiki/modules/credentials]], [[wiki/modules/ui]], [[wiki/modules/status-bar]]

## Architecture Decisions

- **Keychain over UserDefaults**: API keys are secrets and must not be stored in plaintext plist files. The migration runs once on `ContentView.onAppear` and clears the old UserDefaults entries after a successful Keychain write.
- **SecureField for input**: The API key input uses `SecureField` with `.privacySensitive(true)` to mask the value and prevent it from appearing in screenshots or accessibility reads.
- **Singleton KeychainManager**: A single shared instance avoids confusion about which Keychain service/account combinations are in use.

## Flow

See [[wiki/flows/provider-configuration]] for the settings save flow.
