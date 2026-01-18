import Foundation
import Security

/// Secure storage for OAuth tokens using macOS Keychain
public final class KeychainStore: Sendable {
    private let service: String
    private let oauthTokenKey = "oauth-token"

    public init(service: String = "com.cadence.app") {
        self.service = service
    }

    // MARK: - OAuth Token

    public func getOAuthToken() -> String? {
        guard let data = load(account: oauthTokenKey) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    public func setOAuthToken(_ token: String) {
        let data = Data(token.utf8)
        store(data: data, account: oauthTokenKey)
    }

    public func clearOAuthToken() {
        delete(account: oauthTokenKey)
    }

    public func hasOAuthToken() -> Bool {
        getOAuthToken() != nil
    }

    // MARK: - Generic Keychain Operations

    private func load(account: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    private func store(data: Data, account: String) {
        // Delete existing item first
        delete(account: account)

        // Add new item
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecValueData as String: data
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    private func delete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(query as CFDictionary)
    }
}
