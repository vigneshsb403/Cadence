import Foundation
import Observation
import Logging
import CadenceCore

/// Loading state for the app
public enum LoadingState: Equatable {
    case idle
    case loading
    case error(FetchError)

    public static func == (lhs: LoadingState, rhs: LoadingState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading):
            return true
        case (.error(let e1), .error(let e2)):
            return e1 == e2
        default:
            return false
        }
    }
}

/// Observable app state for SwiftUI
@MainActor
@Observable
public final class AppState {
    /// Current loading state
    public var loadingState: LoadingState = .idle

    /// Current usage snapshot
    public var currentSnapshot: UsageSnapshot?

    /// OAuth token input (for settings)
    public var oauthTokenInput: String = ""

    private let logger: Logger
    private let orchestrator: UsageOrchestrator
    private let memoryCache: MemoryCache

    public init(logger: Logger) {
        self.logger = logger
        self.orchestrator = UsageOrchestrator(logger: logger)
        self.memoryCache = MemoryCache()
    }

    /// Refresh usage data
    public func refresh() async {
        guard loadingState != .loading else {
            logger.info("Already loading, skipping refresh")
            return
        }

        loadingState = .loading
        logger.info("Starting refresh...")

        let snapshot = await orchestrator.fetchUsage()

        if let error = snapshot.error {
            loadingState = .error(error)
            logger.warning("Refresh failed: \(error.localizedDescription)")
        } else {
            loadingState = .idle
            currentSnapshot = snapshot
            await memoryCache.set(snapshot)
            logger.info("Refresh complete: \(Int(snapshot.session5Hour.usedPercent))% used")
        }
    }

    /// Save OAuth token
    public func saveOAuthToken() async {
        let token = oauthTokenInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else { return }

        await orchestrator.setOAuthToken(token)
        oauthTokenInput = ""
        logger.info("OAuth token saved")

        // Refresh to test the token
        await refresh()
    }

    /// Clear OAuth token
    public func clearOAuthToken() async {
        await orchestrator.clearOAuthToken()
        logger.info("OAuth token cleared")
    }

    /// Check if OAuth token is configured
    public func hasOAuthToken() async -> Bool {
        await orchestrator.hasOAuthToken()
    }

    /// Menu bar display text
    public var menuBarText: String {
        switch loadingState {
        case .loading:
            return "🧠 ..."
        case .idle:
            if let snapshot = currentSnapshot {
                let percent = Int(snapshot.session5Hour.usedPercent.rounded())
                return "🧠 \(percent)%"
            }
            return "🧠 --"
        case .error:
            return "🧠 --"
        }
    }

    /// Check if we're loading
    public var isLoading: Bool {
        loadingState == .loading
    }
}
