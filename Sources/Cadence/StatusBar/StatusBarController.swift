import AppKit
import SwiftUI
import Logging
import CadenceCore

/// Controls the menu bar status item
@MainActor
final class StatusBarController {
    private let statusItem: NSStatusItem
    private let logger: Logger
    private let appState: AppState
    private var popover: NSPopover?
    private var eventMonitor: Any?

    init(logger: Logger) {
        self.logger = logger
        self.appState = AppState(logger: logger)

        // Create status bar item
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        // Configure button
        if let button = statusItem.button {
            button.title = appState.menuBarText
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }

        // Set up state observation
        setupObservation()

        logger.info("StatusBarController initialized")
    }

    @objc private func statusBarButtonClicked() {
        togglePopover()
    }

    private func togglePopover() {
        if let popover = popover, popover.isShown {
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

        // Monitor for clicks outside popover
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

    private func updateMenuBarText() {
        statusItem.button?.title = appState.menuBarText
    }

    private func setupObservation() {
        // Use Swift Observation to watch for state changes
        Task { @MainActor [weak self] in
            while let self = self {
                withObservationTracking {
                    _ = self.appState.menuBarText
                } onChange: {
                    Task { @MainActor [weak self] in
                        self?.updateMenuBarText()
                    }
                }
                // Small delay to prevent tight loop
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
    }
}
