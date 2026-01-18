import Foundation

/// A snapshot of Claude usage at a point in time
public struct UsageSnapshot: Sendable, Equatable {
    /// 5-hour session window usage
    public let session5Hour: RateWindow

    /// 7-day weekly usage (optional - may not always be available)
    public let weeklyAllModels: RateWindow?

    /// When this snapshot was fetched
    public let fetchedAt: Date

    /// Account email if detected
    public let accountEmail: String?

    /// Error if fetch failed
    public let error: FetchError?

    /// True if this snapshot contains an error
    public var hasError: Bool {
        error != nil
    }

    /// True if data is valid (no error)
    public var isValid: Bool {
        error == nil
    }

    public init(
        session5Hour: RateWindow,
        weeklyAllModels: RateWindow? = nil,
        fetchedAt: Date = Date(),
        accountEmail: String? = nil,
        error: FetchError? = nil
    ) {
        self.session5Hour = session5Hour
        self.weeklyAllModels = weeklyAllModels
        self.fetchedAt = fetchedAt
        self.accountEmail = accountEmail
        self.error = error
    }

    /// Creates an error snapshot
    public static func error(_ error: FetchError) -> UsageSnapshot {
        UsageSnapshot(
            session5Hour: RateWindow(usedPercent: 0),
            error: error
        )
    }
}
