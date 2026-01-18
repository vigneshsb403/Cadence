import Foundation

/// Represents a rate limit window (5-hour session or 7-day weekly)
public struct RateWindow: Sendable, Equatable {
    /// Percentage of the limit used (0-100)
    public let usedPercent: Double

    /// When the window resets
    public let resetsAt: Date?

    /// Human-readable reset description (e.g., "Resets in 2h 34m")
    public let resetDescription: String?

    /// Remaining percentage (100 - usedPercent)
    public var remainingPercent: Int {
        max(0, 100 - Int(usedPercent.rounded()))
    }

    public init(
        usedPercent: Double,
        resetsAt: Date? = nil,
        resetDescription: String? = nil
    ) {
        self.usedPercent = min(100, max(0, usedPercent))
        self.resetsAt = resetsAt
        self.resetDescription = resetDescription
    }

    /// Formats the reset time relative to now
    public func formattedResetTime(from now: Date = Date()) -> String? {
        guard let resetsAt else { return resetDescription }

        let interval = resetsAt.timeIntervalSince(now)
        guard interval > 0 else { return "Resetting soon" }

        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if hours > 24 {
            let days = hours / 24
            return "Resets in \(days)d \(hours % 24)h"
        } else if hours > 0 {
            return "Resets in \(hours)h \(minutes)m"
        } else {
            return "Resets in \(minutes)m"
        }
    }
}
