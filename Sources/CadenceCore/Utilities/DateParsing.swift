import Foundation

/// Shared date parsing utilities
enum DateParsing {
    /// Parse ISO8601 date string, handling both with and without fractional seconds
    static func parseISO8601(_ string: String?) -> Date? {
        guard let string else { return nil }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: string) {
            return date
        }

        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: string)
    }
}
