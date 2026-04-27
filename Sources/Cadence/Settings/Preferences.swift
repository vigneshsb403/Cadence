import Foundation
import Observation

@MainActor
@Observable
public final class Preferences {
    public static let shared = Preferences()

    private let defaults: UserDefaults

    public var showAllLimits: Bool {
        didSet { defaults.set(showAllLimits, forKey: Keys.showAllLimits) }
    }
    public var showWeekly: Bool {
        didSet { defaults.set(showWeekly, forKey: Keys.showWeekly) }
    }
    public var showSession: Bool {
        didSet { defaults.set(showSession, forKey: Keys.showSession) }
    }
    public var showDesign: Bool {
        didSet { defaults.set(showDesign, forKey: Keys.showDesign) }
    }
    public var enableAlerts: Bool {
        didSet { defaults.set(enableAlerts, forKey: Keys.enableAlerts) }
    }
    public var weeklyWarning: Bool {
        didSet { defaults.set(weeklyWarning, forKey: Keys.weeklyWarning) }
    }
    public var sessionWarning: Bool {
        didSet { defaults.set(sessionWarning, forKey: Keys.sessionWarning) }
    }
    public var launchAtLogin: Bool {
        didSet { defaults.set(launchAtLogin, forKey: Keys.launchAtLogin) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Keys.showAllLimits: true,
            Keys.showWeekly: true,
            Keys.showSession: true,
            Keys.showDesign: false,
            Keys.enableAlerts: true,
            Keys.weeklyWarning: true,
            Keys.sessionWarning: false,
            Keys.launchAtLogin: false,
        ])
        self.showAllLimits = defaults.bool(forKey: Keys.showAllLimits)
        self.showWeekly = defaults.bool(forKey: Keys.showWeekly)
        self.showSession = defaults.bool(forKey: Keys.showSession)
        self.showDesign = defaults.bool(forKey: Keys.showDesign)
        self.enableAlerts = defaults.bool(forKey: Keys.enableAlerts)
        self.weeklyWarning = defaults.bool(forKey: Keys.weeklyWarning)
        self.sessionWarning = defaults.bool(forKey: Keys.sessionWarning)
        self.launchAtLogin = defaults.bool(forKey: Keys.launchAtLogin)
    }

    private enum Keys {
        static let showAllLimits = "cadence.showAllLimits"
        static let showWeekly = "cadence.showWeekly"
        static let showSession = "cadence.showSession"
        static let showDesign = "cadence.showDesign"
        static let enableAlerts = "cadence.enableAlerts"
        static let weeklyWarning = "cadence.weeklyWarning"
        static let sessionWarning = "cadence.sessionWarning"
        static let launchAtLogin = "cadence.launchAtLogin"
    }
}
