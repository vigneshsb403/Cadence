import AppKit
import SwiftUI
import Logging
import CadenceCore
import ServiceManagement

/// Controls the menu bar status item
@MainActor
final class StatusBarController {
    private let statusItem: NSStatusItem
    private let logger: Logger
    private let appState: AppState
    private let prefs: Preferences
    private var popover: NSPopover?
    private var eventMonitor: Any?
    private var settingsController: SettingsWindowController?
    private var lastLaunchAtLogin: Bool

    init(logger: Logger) {
        self.logger = logger
        let prefs = Preferences.shared
        self.prefs = prefs
        self.appState = AppState(logger: logger, prefs: prefs)
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.lastLaunchAtLogin = prefs.launchAtLogin

        if let button = statusItem.button {
            button.title = appState.menuBarText
            button.target = self
            button.action = #selector(statusBarButtonClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        observeMenuBarText()
        observeLaunchAtLogin()
        applyLaunchAtLoginPreference()

        logger.info("StatusBarController initialized")
    }

    @objc private func statusBarButtonClicked(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp {
            showContextMenu()
            return
        }

        if !prefs.showAllLimits {
            logger.debug("Left-click ignored — limits hidden by master toggle")
            return
        }

        if popover?.isShown == true {
            closePopover()
        } else {
            showPopover()
        }
    }

    private func showPopover() {
        guard let button = statusItem.button else { return }

        let popover = NSPopover()
        popover.contentSize = NSSize(width: 320, height: 280)
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(
            rootView: UsagePopoverView(state: appState)
        )

        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        self.popover = popover

        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.closePopover()
        }

        logger.debug("Popover shown")
    }

    private func closePopover() {
        popover?.performClose(nil)
        popover = nil

        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
            self.eventMonitor = nil
        }

        logger.debug("Popover closed")
    }

    private func showContextMenu() {
        let menu = NSMenu()

        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: "")
        settingsItem.target = self
        menu.addItem(settingsItem)

        let refreshItem = NSMenuItem(title: "Refresh", action: #selector(refreshTapped), keyEquivalent: "")
        refreshItem.target = self
        menu.addItem(refreshItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit Cadence", action: #selector(quitTapped), keyEquivalent: "")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func openSettings() {
        if let popover, popover.isShown { closePopover() }
        if settingsController == nil {
            settingsController = SettingsWindowController(prefs: prefs) { [weak self] in
                self?.applyLaunchAtLoginPreference()
            }
        }
        settingsController?.show()
    }

    @objc private func refreshTapped() {
        Task { await appState.refresh() }
    }

    @objc private func quitTapped() {
        NSApplication.shared.terminate(nil)
    }

    private func observeMenuBarText() {
        withObservationTracking {
            _ = appState.menuBarText
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.statusItem.button?.title = self?.appState.menuBarText ?? ""
                self?.observeMenuBarText()
            }
        }
    }

    private func observeLaunchAtLogin() {
        withObservationTracking {
            _ = prefs.launchAtLogin
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.applyLaunchAtLoginPreference()
                self?.observeLaunchAtLogin()
            }
        }
    }

    private func applyLaunchAtLoginPreference() {
        guard #available(macOS 13.0, *) else { return }
        let desired = prefs.launchAtLogin
        do {
            if desired {
                try SMAppService.mainApp.register()
                logger.info("Login item registered")
            } else {
                try SMAppService.mainApp.unregister()
                logger.info("Login item unregistered")
            }
            lastLaunchAtLogin = desired
        } catch {
            logger.warning("Failed to update login item: \(error.localizedDescription)")
        }
    }
}
