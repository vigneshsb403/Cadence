import Foundation
import Logging

/// Fetches Claude usage via OAuth API
public actor OAuthFetcher {
    private let logger: Logger
    private static let endpoint = "https://api.anthropic.com/api/oauth/usage"
    private static let betaHeader = "oauth-2025-04-20"

    public init(logger: Logger) {
        self.logger = logger
    }

    /// Fetch usage data using OAuth access token
    public func fetchUsage(accessToken: String) async throws -> UsageSnapshot {
        logger.info("Fetching usage via OAuth API")

        guard let url = URL(string: Self.endpoint) else {
            throw FetchError.oauthInvalidToken
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Self.betaHeader, forHTTPHeaderField: "anthropic-beta")
        request.setValue("Cadence/1.0", forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw FetchError.oauthNetworkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw FetchError.oauthNetworkError("Invalid response")
        }

        switch httpResponse.statusCode {
        case 200:
            return try parseResponse(data)
        case 401, 403:
            throw FetchError.oauthUnauthorized
        default:
            let body = String(data: data, encoding: .utf8) ?? "No response body"
            let truncated = body.count > 200 ? String(body.prefix(200)) + "..." : body
            throw FetchError.oauthNetworkError("HTTP \(httpResponse.statusCode): \(truncated)")
        }
    }

    private func parseResponse(_ data: Data) throws -> UsageSnapshot {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw FetchError.oauthInvalidToken
        }

        // Parse five_hour window (required)
        guard let fiveHourData = json["five_hour"] as? [String: Any],
              let utilization = extractUtilization(from: fiveHourData) else {
            logger.error("Missing five_hour data in response")
            throw FetchError.oauthInvalidToken
        }

        let sessionResetDate = parseISO8601Date(fiveHourData["resets_at"] as? String)
        let session = RateWindow(
            usedPercent: utilization,
            resetsAt: sessionResetDate,
            resetDescription: nil
        )

        // Parse seven_day window (optional)
        var weekly: RateWindow?
        if let sevenDayData = json["seven_day"] as? [String: Any],
           let weeklyUtil = extractUtilization(from: sevenDayData) {
            let weeklyResetDate = parseISO8601Date(sevenDayData["resets_at"] as? String)
            weekly = RateWindow(
                usedPercent: weeklyUtil,
                resetsAt: weeklyResetDate,
                resetDescription: nil
            )
        }

        logger.info("OAuth fetch successful: \(Int(utilization))% session used")

        return UsageSnapshot(
            session5Hour: session,
            weeklyAllModels: weekly,
            accountEmail: nil
        )
    }

    private func extractUtilization(from dict: [String: Any]) -> Double? {
        if let utilization = dict["utilization"] as? Double {
            return utilization
        } else if let utilization = dict["utilization"] as? Int {
            return Double(utilization)
        } else if let pctUsed = dict["pct_used"] as? Double {
            return pctUsed
        } else if let pctUsed = dict["pct_used"] as? Int {
            return Double(pctUsed)
        }
        return nil
    }

    private func parseISO8601Date(_ string: String?) -> Date? {
        guard let string else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: string) {
            return date
        }
        // Try without fractional seconds
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: string)
    }
}
