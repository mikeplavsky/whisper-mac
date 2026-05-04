<!-- wiki:sources: whisperer/ContentView.swift, whisperer/KeychainManager.swift -->

# Provider Configuration

## Purpose

The flow for switching between OpenAI and Azure backends and saving credentials.

Supports: [[wiki/features/provider-switching]], [[wiki/features/credential-management]]

## Entry Points

- [[whisperer/ContentView.swift|ContentView.swift]]: "Use Azure OpenAI" toggle binding
- [[whisperer/ContentView.swift|ContentView.swift]]: "Save" button action

## Sequence Diagram

```mermaid
sequenceDiagram
    participant User
    participant CV as ContentView
    participant UD as UserDefaults
    participant KC as KeychainManager

    Note over CV: On appear
    CV->>KC: migrateFromUserDefaults()
    KC->>UD: read OPENAI_API_KEY
    KC->>KC: saveKey to Keychain
    KC->>UD: removeObject(OPENAI_API_KEY)

    Note over User: Toggle provider
    User->>CV: Toggle "Use Azure OpenAI"
    CV->>UD: set IS_USING_AZURE
    CV->>CV: updateCredentials(forAzure:)
    CV->>KC: read azureOpenAIKey or openAIKey
    CV->>UD: read endpoint URL
    alt credentials missing
        CV->>CV: showSettings = true
    end

    Note over User: Save credentials
    User->>CV: Enter URL + API key, click Save
    CV->>KC: set openAIKey or azureOpenAIKey
    CV->>UD: set TRANSCRIPTION_SERVICE_URL or AZURE_OPENAI_ENDPOINT
    CV->>CV: showSettings = false
```

## Step-by-Step Execution

1. **Migration (one-time)** — [[whisperer/ContentView.swift|ContentView.swift]]:`onAppear`: calls `KeychainManager.shared.migrateFromUserDefaults()`. Reads `OPENAI_API_KEY` and `AZURE_OPENAI_API_KEY` from UserDefaults, saves to Keychain, removes from UserDefaults.
2. **Toggle provider** — [[whisperer/ContentView.swift|ContentView.swift]]: Toggle binding sets `isUsingAzure`, writes `IS_USING_AZURE` to UserDefaults, calls `updateCredentials(forAzure:)`.
3. **Load credentials** — `updateCredentials` reads the appropriate Keychain key and UserDefaults URL for the selected provider.
4. **Show settings if needed** — if `apiKey.isEmpty || serviceURL.isEmpty`, `showSettings` is set to `true`.
5. **Save** — writes `apiKey` to Keychain via `KeychainManager.shared`, writes `serviceURL` to UserDefaults, hides settings form.
6. **Clear all** — status bar "Clear API Key" callback: sets both Keychain keys to nil, removes both URL defaults, shows settings form.

## Important Files

| File | Role in Flow |
|------|-------------|
| [[whisperer/ContentView.swift\|ContentView.swift]] | UI and orchestration for provider switching and credential saving |
| [[whisperer/KeychainManager.swift\|KeychainManager.swift]] | Secure storage CRUD and migration |

## Data and State

- `isUsingAzure` (State + UserDefaults) — controls which credential set is shown and loaded
- `apiKey` / `serviceURL` (State) — current credentials, loaded from Keychain/UserDefaults on toggle
- `showSettings` (State) — auto-true when credentials are missing
- `tempApiKey` (State) — intermediate value from SecureField, copied to `apiKey` on Save

## Related Pages

- [[wiki/features/provider-switching]]
- [[wiki/features/credential-management]]
- [[wiki/modules/credentials]]
- [[wiki/modules/ui]]
