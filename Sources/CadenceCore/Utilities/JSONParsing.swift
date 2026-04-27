import Foundation

/// Shared JSON parsing utilities
enum JSONParsing {
    /// Extract utilization percentage from a dictionary, handling both Double and Int values
    static func extractUtilization(from dict: [String: Any]) -> Double? {
        // Try "utilization" key first
        if let value = dict["utilization"] {
            return parseNumericValue(value)
        }
        // Fall back to "pct_used" key
        if let value = dict["pct_used"] {
            return parseNumericValue(value)
        }
        return nil
    }

    private static func parseNumericValue(_ value: Any) -> Double? {
        switch value {
        case let double as Double:
            return double
        case let int as Int:
            return Double(int)
        default:
            return nil
        }
    }
}
