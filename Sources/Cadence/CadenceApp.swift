import SwiftUI
import Logging

@main
struct CadenceApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // Initialize logging system
        LoggingSystem.bootstrap { label in
            var handler = StreamLogHandler.standardOutput(label: label)
            #if DEBUG
            handler.logLevel = .debug
            #else
            handler.logLevel = .info
            #endif
            return handler
        }
    }

    var body: some Scene {
        // Hidden window to keep SwiftUI lifecycle alive
        WindowGroup("CadenceLifecycle") {
            Color.clear
                .frame(width: 1, height: 1)
                .onAppear {
                    hideLifecycleWindow()
                }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1, height: 1)
    }

    private func hideLifecycleWindow() {
        DispatchQueue.main.async {
            if let window = NSApp.windows.first(where: { $0.title == "CadenceLifecycle" }) {
                window.styleMask = [.borderless]
                window.collectionBehavior = [.auxiliary, .ignoresCycle, .transient]
                window.level = .floating
                window.alphaValue = 0
                window.backgroundColor = .clear
                window.ignoresMouseEvents = true
                window.setFrameOrigin(NSPoint(x: -10000, y: -10000))
            }
        }
    }
}
