import Foundation
import Security

class KeychainManager {
    static let shared = KeychainManager()

    private let service = "mikep.whisperer"

    // Account names for different keys
    static let openAIAccount = "openai-api-key"
    static let azureOpenAIAccount = "azure-openai-api-key"

    private init() {}

    func saveKey(_ key: String, account: String) -> Bool {
        // Delete existing key first
        deleteKey(account: account)

        guard let data = key.data(using: .utf8) else { return false }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    func getKey(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let key = String(data: data, encoding: .utf8) else {
            return nil
        }

        return key
    }

    @discardableResult
    func deleteKey(account: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    // Convenience methods for specific keys
    var openAIKey: String? {
        get { getKey(account: KeychainManager.openAIAccount) }
        set {
            if let key = newValue, !key.isEmpty {
                saveKey(key, account: KeychainManager.openAIAccount)
            } else {
                deleteKey(account: KeychainManager.openAIAccount)
            }
        }
    }

    var azureOpenAIKey: String? {
        get { getKey(account: KeychainManager.azureOpenAIAccount) }
        set {
            if let key = newValue, !key.isEmpty {
                saveKey(key, account: KeychainManager.azureOpenAIAccount)
            } else {
                deleteKey(account: KeychainManager.azureOpenAIAccount)
            }
        }
    }

    // Migration from UserDefaults
    func migrateFromUserDefaults() {
        // Migrate OpenAI key
        if let openAIKey = UserDefaults.standard.string(forKey: "OPENAI_API_KEY"), !openAIKey.isEmpty {
            if saveKey(openAIKey, account: KeychainManager.openAIAccount) {
                UserDefaults.standard.removeObject(forKey: "OPENAI_API_KEY")
                print("Migrated OpenAI API key to Keychain")
            }
        }

        // Migrate Azure key
        if let azureKey = UserDefaults.standard.string(forKey: "AZURE_OPENAI_API_KEY"), !azureKey.isEmpty {
            if saveKey(azureKey, account: KeychainManager.azureOpenAIAccount) {
                UserDefaults.standard.removeObject(forKey: "AZURE_OPENAI_API_KEY")
                print("Migrated Azure OpenAI API key to Keychain")
            }
        }
    }
}
