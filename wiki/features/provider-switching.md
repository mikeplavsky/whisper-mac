<!-- wiki:sources: whisperer/TranscriptionService.swift, whisperer/ContentView.swift -->

# Provider Switching

## What It Does

Lets the user choose between OpenAI's API and Azure OpenAI as the transcription backend. Each provider has its own endpoint URL and API key, stored independently.

## User Journey

1. User toggles "Use Azure OpenAI" in the main view
2. The service URL and API key fields update to show the selected provider's values
3. If credentials are missing for the selected provider, the settings form appears
4. User enters the endpoint URL and API key, clicks Save
5. Subsequent transcription requests use the selected provider's auth scheme

## Implementation

| Component | File | Role |
|-----------|------|------|
| Provider Detection | [[whisperer/TranscriptionService.swift\|TranscriptionService.swift]] | `Provider.detect(from:)` inspects URL for `"openai.com"` or `"azure"` |
| Settings UI | [[whisperer/ContentView.swift\|ContentView.swift]] | Toggle binding, `updateCredentials(forAzure:)`, save logic |
| Key Storage | [[whisperer/KeychainManager.swift\|KeychainManager.swift]] | Separate Keychain entries for OpenAI and Azure keys |

Key modules: [[wiki/modules/transcription]], [[wiki/modules/ui]], [[wiki/modules/credentials]]

## Architecture Decisions

- **URL-based provider detection**: Rather than passing the provider enum through to `TranscriptionService`, the service re-detects the provider from the URL at request time. This means the `IS_USING_AZURE` UserDefaults flag only controls the UI — the actual auth header is determined by URL pattern matching. If the URL contains `"azure"`, it uses `api-key` header; if it contains `"openai.com"`, it uses `Bearer` token. Unknown URLs default to OpenAI-style auth.
- **Independent credentials per provider**: Switching providers doesn't clear the other provider's credentials. Users can switch back and forth without re-entering keys.

## Persistence

| Key | Storage | Purpose |
|-----|---------|---------|
| `IS_USING_AZURE` | UserDefaults | Which provider's UI to show |
| `TRANSCRIPTION_SERVICE_URL` | UserDefaults | OpenAI endpoint URL |
| `AZURE_OPENAI_ENDPOINT` | UserDefaults | Azure endpoint URL |
| OpenAI API key | Keychain (`openai-api-key`) | Auth token |
| Azure API key | Keychain (`azure-openai-api-key`) | Auth token |

## Flow

See [[wiki/flows/provider-configuration]] for the full sequence diagram.
