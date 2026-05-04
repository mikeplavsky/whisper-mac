<!-- wiki:sources: whisperer/KeychainManager.swift -->

# Credentials

## Responsibility

Provides secure storage for API keys using the macOS Keychain. Handles migration of keys that were previously stored in `UserDefaults` (insecure) to the Keychain.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/KeychainManager.swift\|KeychainManager.swift]] | Singleton Keychain CRUD wrapper with migration logic |

## Public Interfaces

- **`KeychainManager.shared`** — singleton instance.
  - `openAIKey: String?` — computed property (get/set) for the OpenAI API key.
  - `azureOpenAIKey: String?` — computed property (get/set) for the Azure API key.
  - `migrateFromUserDefaults()` — one-time migration: reads `OPENAI_API_KEY` and `AZURE_OPENAI_API_KEY` from `UserDefaults`, saves them to Keychain, then removes the `UserDefaults` entries.

**Internal API (used by the computed properties):**
- `saveKey(_:account:) -> Bool`
- `getKey(account:) -> String?`
- `deleteKey(account:) -> Bool`

## Keychain Configuration

- **Service:** `"mikep.whisperer"`
- **Accounts:** `"openai-api-key"`, `"azure-openai-api-key"`
- Uses `kSecClassGenericPassword` with `kSecAttrService` + `kSecAttrAccount` as the composite key.

## Features Supported

This module implements:
- [[wiki/features/credential-management]] — secure API key storage and retrieval

## Dependencies

- `Foundation`, `Security` (system frameworks)
- No internal module dependencies — this is a leaf service

## Used By

- [[wiki/modules/ui]] — `ContentView` reads/writes keys via `KeychainManager.shared`, calls `migrateFromUserDefaults()` on appear

## Error Handling

- `saveKey` deletes any existing entry first to avoid `errSecDuplicateItem`, then returns a Bool.
- `deleteKey` treats `errSecItemNotFound` as success.
- Setting a key property to `nil` or empty string deletes the entry.
- No errors are surfaced to the UI — failures are silent.

## Tests

No dedicated tests for this module.

## Related Pages

- [[wiki/architecture/overview]]
- [[wiki/flows/provider-configuration]]
