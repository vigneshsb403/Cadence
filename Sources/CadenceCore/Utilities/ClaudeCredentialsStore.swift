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
        // Claude stores credentials as JSON
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        // Look for OAuth token under claudeAiOauth key
        if let oauthToken = json["claudeAiOauth"] as? [String: Any] {
            if let accessToken = oauthToken["accessToken"] as? String {
                // expiresAt is Unix timestamp in milliseconds
                let expiresAt = parseExpiresAt(oauthToken["expiresAt"])
                let scopes = oauthToken["scopes"] as? [String] ?? []
                return ClaudeCredentials(
                    accessToken: accessToken,
                    expiresAt: expiresAt,
                    scopes: scopes
                )
            }
        }

        // Alternative structure (top-level)
        if let accessToken = json["accessToken"] as? String {
            let expiresAt = parseExpiresAt(json["expiresAt"])
            let scopes = json["scopes"] as? [String] ?? []
            return ClaudeCredentials(
                accessToken: accessToken,
                expiresAt: expiresAt,
                scopes: scopes
            )
        }

        return nil
    }

    private func parseExpiresAt(_ value: Any?) -> Date? {
        // Handle Unix timestamp in milliseconds (most common)
        if let timestamp = value as? Int64 {
            return Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        }
        if let timestamp = value as? Int {
            return Date(timeIntervalSince1970: Double(timestamp) / 1000.0)
        }
        if let timestamp = value as? Double {
            // Could be milliseconds or seconds depending on magnitude
            if timestamp > 1_000_000_000_000 {
                return Date(timeIntervalSince1970: timestamp / 1000.0)
            } else {
                return Date(timeIntervalSince1970: timestamp)
            }
        }

        // Handle ISO8601 string
        if let string = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: string) {
                return date
            }
            formatter.formatOptions = [.withInternetDateTime]
            return formatter.date(from: string)
        }

        return nil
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
