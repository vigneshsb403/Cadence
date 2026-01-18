import Foundation
import Logging

/// Orchestrates usage fetching with fallback strategy: Claude OAuth → Custom OAuth → Web API → CLI
public actor UsageOrchestrator {
    private let logger: Logger
    private let oauthFetcher: OAuthFetcher
    private let webAPIFetcher: WebAPIFetcher
    private let cliFetcher: CLIFetcher
    private let keychainStore: KeychainStore
    private let claudeCredentialsStore: ClaudeCredentialsStore

    public init(logger: Logger) {
        self.logger = logger
        self.oauthFetcher = OAuthFetcher(logger: logger)
        self.webAPIFetcher = WebAPIFetcher(logger: logger)
        self.cliFetcher = CLIFetcher(logger: logger)
        self.keychainStore = KeychainStore()
        self.claudeCredentialsStore = ClaudeCredentialsStore()
    }

    /// Fetch usage data using fallback strategy
    public func fetchUsage() async -> UsageSnapshot {
        var errors: [String] = []

        // 1. Try Claude CLI's own OAuth credentials first
        if let claudeCreds = claudeCredentialsStore.loadCredentials() {
            if !claudeCreds.isExpired {
                logger.info("Found Claude CLI OAuth credentials, attempting fetch...")
                do {
                    let snapshot = try await oauthFetcher.fetchUsage(accessToken: claudeCreds.accessToken)
                    logger.info("Claude OAuth fetch succeeded")
                    return snapshot
                } catch {
                    let errorMsg = "Claude OAuth: \(error.localizedDescription)"
                    logger.warning("\(errorMsg)")
                    errors.append(errorMsg)
                }
            } else {
                logger.info("Claude OAuth token expired, skipping")
                errors.append("Claude OAuth: Token expired")
            }
        } else {
            logger.info("No Claude CLI credentials found")
        }

        // 2. Try custom OAuth token (if user configured one)
        if let token = keychainStore.getOAuthToken() {
            logger.info("Attempting custom OAuth fetch...")
            do {
                let snapshot = try await oauthFetcher.fetchUsage(accessToken: token)
                logger.info("Custom OAuth fetch succeeded")
                return snapshot
            } catch {
                let errorMsg = "Custom OAuth: \(error.localizedDescription)"
                logger.warning("\(errorMsg)")
                errors.append(errorMsg)

                // Clear invalid token
                if case FetchError.oauthUnauthorized = error {
                    keychainStore.clearOAuthToken()
                    logger.info("Cleared invalid custom OAuth token")
                }
            }
        }

        // 3. Try Web API (Safari cookies)
        logger.info("Attempting Web API fetch...")
        do {
            let sessionKey = try await webAPIFetcher.extractSafariSessionKey()
            let snapshot = try await webAPIFetcher.fetchUsage(sessionKey: sessionKey)
            logger.info("Web API fetch succeeded")
            return snapshot
        } catch {
            let errorMsg = "Web API: \(error.localizedDescription)"
            logger.warning("\(errorMsg)")
            errors.append(errorMsg)
        }

        // 4. Fall back to CLI
        logger.info("Attempting CLI fetch...")
        do {
            let snapshot = try await cliFetcher.fetchUsage()
            logger.info("CLI fetch succeeded")
            return snapshot
        } catch {
            let errorMsg = "CLI: \(error.localizedDescription)"
            logger.warning("\(errorMsg)")
            errors.append(errorMsg)
        }

        // All methods failed
        logger.error("All fetch methods failed")
        return UsageSnapshot.error(.allMethodsFailed(errors))
    }

    /// Store OAuth token for future use
    public func setOAuthToken(_ token: String) {
        keychainStore.setOAuthToken(token)
        logger.info("OAuth token stored")
    }

    /// Clear stored OAuth token
    public func clearOAuthToken() {
        keychainStore.clearOAuthToken()
        logger.info("OAuth token cleared")
    }

    /// Check if OAuth token is configured
    public func hasOAuthToken() -> Bool {
        keychainStore.hasOAuthToken()
    }
}
