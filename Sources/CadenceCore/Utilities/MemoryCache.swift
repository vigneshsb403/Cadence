import Foundation

/// In-memory cache for usage snapshots (cleared on app quit)
public actor MemoryCache {
    private var snapshot: UsageSnapshot?

    public init() {}

    /// Get cached snapshot
    public func get() -> UsageSnapshot? {
        snapshot
    }

    /// Store snapshot in cache
    public func set(_ snapshot: UsageSnapshot) {
        self.snapshot = snapshot
    }

    /// Clear the cache
    public func clear() {
        snapshot = nil
    }

    /// Check if cache has valid data
    public func hasValidData() -> Bool {
        snapshot?.isValid ?? false
    }
}
