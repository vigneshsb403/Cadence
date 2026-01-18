import AppKit
import Logging
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private let logger = Logger(label: "com.cadence.app")

    func applicationDidFinishLaunching(_ notification: Notification) {
        logger.info("Cadence starting...")

        // Initialize status bar controller
        statusBarController = StatusBarController(logger: logger)

        // Enable auto-launch at login
        enableLoginItem()

        logger.info("Cadence ready")
    }

    func applicationWillTerminate(_ notification: Notification) {
        logger.info("Cadence shutting down")
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Don't quit when windows close - we're a menu bar app
        false
    }

    private func enableLoginItem() {
        if #available(macOS 13.0, *) {
            do {
                try SMAppService.mainApp.register()
                logger.info("Login item registered successfully")
            } catch {
                // Don't fail if login item registration fails
                logger.warning("Failed to register login item: \(error.localizedDescription)")
            }
        } else {
            logger.info("Login item not supported on this macOS version")
        }
    }
}
