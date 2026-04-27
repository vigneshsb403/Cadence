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
              let utilization = JSONParsing.extractUtilization(from: fiveHourData) else {
            logger.error("Missing five_hour data in response")
            throw FetchError.oauthInvalidToken
        }

        let session = RateWindow(
            usedPercent: utilization,
            resetsAt: DateParsing.parseISO8601(fiveHourData["resets_at"] as? String)
        )

        // Parse seven_day window (optional)
        let weekly = (json["seven_day"] as? [String: Any])
            .flatMap { sevenDayData -> RateWindow? in
                guard let weeklyUtil = JSONParsing.extractUtilization(from: sevenDayData) else {
                    return nil
                }
                return RateWindow(
                    usedPercent: weeklyUtil,
                    resetsAt: DateParsing.parseISO8601(sevenDayData["resets_at"] as? String)
                )
            }

        logger.info("OAuth fetch successful: \(Int(utilization))% session used")

        return UsageSnapshot(
            session5Hour: session,
            weeklyAllModels: weekly
        )
    }
}
