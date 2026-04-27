import Foundation
import Security

/// Reads Claude CLI OAuth credentials from the system keychain
public final class ClaudeCredentialsStore: Sendable {
    private static let serviceName = "Claude Code-credentials"

    public init() {}

    /// Load OAuth credentials from Claude CLI's keychain entry
    public func loadCredentials() -> ClaudeCredentials? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.serviceName,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data else {
            return nil
        }

        return parseCredentials(data)
    }

    private func parseCredentials(_ data: Data) -> ClaudeCredentials? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        // Try nested claudeAiOauth key first, then top-level
        let tokenData = (json["claudeAiOauth"] as? [String: Any]) ?? json

        guard let accessToken = tokenData["accessToken"] as? String else {
            return nil
        }

        return ClaudeCredentials(
            accessToken: accessToken,
            expiresAt: parseExpiresAt(tokenData["expiresAt"]),
            scopes: tokenData["scopes"] as? [String] ?? []
        )
    }

    private func parseExpiresAt(_ value: Any?) -> Date? {
        switch value {
        case let timestamp as Int64:
            return Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        case let timestamp as Int:
            return Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        case let timestamp as Double:
            // Milliseconds if > 1 trillion, otherwise seconds
            let divisor = timestamp > 1_000_000_000_000 ? 1000.0 : 1.0
            return Date(timeIntervalSince1970: timestamp / divisor)
        case let string as String:
            return DateParsing.parseISO8601(string)
        default:
            return nil
        }
    }
}

/// Represents Claude OAuth credentials
public struct ClaudeCredentials: Sendable {
    public let accessToken: String
    public let expiresAt: Date?
    public let scopes: [String]

    public var isExpired: Bool {
        guard let expiresAt else { return false }
        return Date() >= expiresAt
    }

    public var hasUsageScope: Bool {
        scopes.contains("user:profile") || scopes.isEmpty
    }
}
