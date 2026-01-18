import Foundation

/// Errors that can occur during usage data fetching
public enum FetchError: LocalizedError, Sendable, Equatable {
    // OAuth errors
    case oauthUnauthorized
    case oauthInvalidToken
    case oauthNetworkError(String)

    // Web API errors
    case webAPIUnauthorized
    case webAPINoSessionKey
    case webAPIInvalidResponse
    case webAPINetworkError(String)

    // CLI errors
    case cliNotInstalled
    case cliTimeout
    case cliParseFailed(String)

    // Combined error
    case allMethodsFailed([String])

    public var errorDescription: String? {
        switch self {
        case .oauthUnauthorized:
            return "OAuth token expired or invalid."
        case .oauthInvalidToken:
            return "OAuth token format is invalid."
        case .oauthNetworkError(let detail):
            return "Network error: \(detail)"
        case .webAPIUnauthorized:
            return "Safari session expired."
        case .webAPINoSessionKey:
            return "No Claude session found in Safari."
        case .webAPIInvalidResponse:
            return "Unable to parse API response."
        case .webAPINetworkError(let detail):
            return "Network error: \(detail)"
        case .cliNotInstalled:
            return "Claude CLI not found."
        case .cliTimeout:
            return "Claude CLI timed out."
        case .cliParseFailed(let detail):
            return "Parse failed: \(detail)"
        case .allMethodsFailed(let errors):
            return errors.joined(separator: "\n")
        }
    }

    public var recoverySuggestion: String? {
        switch self {
        case .oauthUnauthorized, .oauthInvalidToken:
            return "Paste a new OAuth token from the Anthropic Console."
        case .oauthNetworkError:
            return "Check your internet connection."
        case .webAPIUnauthorized, .webAPINoSessionKey:
            return "Log into claude.ai in Safari."
        case .webAPIInvalidResponse:
            return "Try refreshing or check if Claude API changed."
        case .webAPINetworkError:
            return "Check your internet connection."
        case .cliNotInstalled:
            return "Install Claude CLI: npm install -g @anthropic-ai/claude-code"
        case .cliTimeout:
            return "Try running 'claude /usage' manually to check."
        case .cliParseFailed:
            return "CLI output format may have changed."
        case .allMethodsFailed:
            return "Check internet, log into claude.ai in Safari, or install Claude CLI."
        }
    }

    /// Short title for UI display
    public var title: String {
        switch self {
        case .oauthUnauthorized, .oauthInvalidToken, .oauthNetworkError:
            return "OAuth Error"
        case .webAPIUnauthorized, .webAPINoSessionKey, .webAPIInvalidResponse, .webAPINetworkError:
            return "Web API Error"
        case .cliNotInstalled, .cliTimeout, .cliParseFailed:
            return "CLI Error"
        case .allMethodsFailed:
            return "All Methods Failed"
        }
    }
}
