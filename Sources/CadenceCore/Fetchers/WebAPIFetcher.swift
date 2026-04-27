import Foundation
import Logging

/// Fetches Claude usage via Web API using Safari session cookies
public actor WebAPIFetcher {
    private let logger: Logger
    private static let baseURL = "https://claude.ai/api"

    public init(logger: Logger) {
        self.logger = logger
    }

    /// Fetch usage using Safari session cookie
    public func fetchUsage(sessionKey: String) async throws -> UsageSnapshot {
        logger.info("Fetching usage via Web API")

        // 1. Get organization ID
        let orgID = try await fetchOrganizationID(sessionKey: sessionKey)

        // 2. Fetch usage data
        return try await fetchUsageData(orgID: orgID, sessionKey: sessionKey)
    }

    /// Extract session key from Safari cookies (requires Full Disk Access)
    public func extractSafariSessionKey() throws -> String {
        logger.info("Attempting to extract Safari session key")

        // Safari cookies are stored in ~/Library/Cookies/Cookies.binarycookies
        // This requires Full Disk Access permission
        let cookiePath = NSHomeDirectory() + "/Library/Cookies/Cookies.binarycookies"

        guard FileManager.default.isReadableFile(atPath: cookiePath) else {
            logger.warning("Cannot access Safari cookies - Full Disk Access required")
            throw FetchError.webAPINoSessionKey
        }

        // Read and parse binary cookies
        // Safari's binarycookies format is complex - for MVP we'll use a simpler approach
        // In production, use SweetCookieKit or similar

        // For now, check HTTPCookieStorage for shared cookies
        if let cookies = HTTPCookieStorage.shared.cookies(for: URL(string: "https://claude.ai")!) {
            for cookie in cookies where cookie.name == "sessionKey" {
                let value = cookie.value.trimmingCharacters(in: .whitespacesAndNewlines)
                if value.hasPrefix("sk-ant-") {
                    logger.info("Found session key from shared cookie storage")
                    return value
                }
            }
        }

        logger.warning("No valid session key found")
        throw FetchError.webAPINoSessionKey
    }

    private func fetchOrganizationID(sessionKey: String) async throws -> String {
        guard let url = URL(string: "\(Self.baseURL)/organizations") else {
            throw FetchError.webAPIInvalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("sessionKey=\(sessionKey)", forHTTPHeaderField: "Cookie")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 15

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw FetchError.webAPINetworkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw FetchError.webAPIInvalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            break
        case 401, 403:
            throw FetchError.webAPIUnauthorized
        default:
            throw FetchError.webAPINetworkError("HTTP \(httpResponse.statusCode)")
        }

        // Parse organizations array
        guard let orgs = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            throw FetchError.webAPIInvalidResponse
        }

        // Find organization with "chat" capability, or use first one
        let chatOrg = orgs.first { org in
            (org["capabilities"] as? [String])?.contains("chat") ?? false
        }
        let selectedOrg = chatOrg ?? orgs.first

        guard let selectedOrg,
              let orgID = selectedOrg["uuid"] as? String ?? selectedOrg["id"] as? String else {
            logger.error("No organization found in response")
            throw FetchError.webAPIInvalidResponse
        }

        logger.info("Found organization: \(orgID.prefix(8))...")
        return orgID
    }

    private func fetchUsageData(orgID: String, sessionKey: String) async throws -> UsageSnapshot {
        guard let url = URL(string: "\(Self.baseURL)/organizations/\(orgID)/usage") else {
            throw FetchError.webAPIInvalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("sessionKey=\(sessionKey)", forHTTPHeaderField: "Cookie")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 15

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw FetchError.webAPINetworkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw FetchError.webAPIInvalidResponse
        }

        return try parseUsageResponse(data)
    }

    private func parseUsageResponse(_ data: Data) throws -> UsageSnapshot {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw FetchError.webAPIInvalidResponse
        }

        // Parse five_hour window (required)
        guard let fiveHourData = json["five_hour"] as? [String: Any],
              let utilization = JSONParsing.extractUtilization(from: fiveHourData) else {
            throw FetchError.webAPIInvalidResponse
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

        logger.info("Web API fetch successful: \(Int(utilization))% session used")

        return UsageSnapshot(
            session5Hour: session,
            weeklyAllModels: weekly
        )
    }
}
