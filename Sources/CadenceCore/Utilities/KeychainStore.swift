import Foundation

/// Storage for OAuth tokens using UserDefaults
/// Note: Tokens are stored in plain text at ~/Library/Preferences/
public final class KeychainStore: Sendable {
    private let suiteName: String
    private let oauthTokenKey = "oauth-token"

    public init(service: String = "com.cadence.app") {
        self.suiteName = service
    }

    private var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    // MARK: - OAuth Token

    public func getOAuthToken() -> String? {
        defaults.string(forKey: oauthTokenKey)
    }

    public func setOAuthToken(_ token: String) {
        defaults.set(token, forKey: oauthTokenKey)
    }

    public func clearOAuthToken() {
        defaults.removeObject(forKey: oauthTokenKey)
    }

    public func hasOAuthToken() -> Bool {
        getOAuthToken() != nil
    }
}
