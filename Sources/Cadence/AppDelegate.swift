import AppKit
import Logging

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private let logger = Logger(label: "com.cadence.app")

    func applicationDidFinishLaunching(_ notification: Notification) {
        logger.info("Cadence starting...")

        // StatusBarController owns Preferences and applies launch-at-login
        // based on the user's saved choice (default: off).
        statusBarController = StatusBarController(logger: logger)

        logger.info("Cadence ready")
    }

    func applicationWillTerminate(_ notification: Notification) {
        logger.info("Cadence shutting down")
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Don't quit when windows close - we're a menu bar app
        false
    }
}
