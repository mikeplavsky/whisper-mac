//
//  whispererApp.swift
//  whisperer
//
//  Created by Mikhail Plavskii on 2025-01-04.
//

import SwiftUI
import OSLog

@main
struct whispererApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                keyboardMonitor: appDelegate.keyboardMonitor,
                statusBarManager: appDelegate.statusBarManager
            )
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "whisperer", category: "AppDelegate")
    var window: NSWindow?
    private var configuredWindowID: ObjectIdentifier?
    let keyboardMonitor = KeyboardMonitor()
    let statusBarManager = StatusBarManager()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApplication.shared.setActivationPolicy(.accessory)
        logger.info("Application did finish launching.")
    }

    @MainActor
    func attachWindowIfNeeded(_ window: NSWindow) {
        let windowID = ObjectIdentifier(window)
        if configuredWindowID != windowID {
            configuredWindowID = windowID
            configureMainWindow(window)
        }

        if self.window !== window {
            self.window = window
        }
        window.isReleasedWhenClosed = false
        window.delegate = self
    }

    @MainActor
    func configureMainWindow(_ window: NSWindow) {
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.setFrame(NSRect(x: 0, y: 0, width: 200, height: 300), display: true)
        window.center()
        window.orderOut(nil)
    }

    @MainActor
    func showMainWindow() {
        guard let windowToShow = window ?? NSApplication.shared.windows.first(where: { $0.canBecomeKey }) else {
            logger.error("Show requested, but no key-capable window was found.")
            return
        }

        attachWindowIfNeeded(windowToShow)
        windowToShow.collectionBehavior.insert(.canJoinAllSpaces)
        windowToShow.collectionBehavior.insert(.fullScreenAuxiliary)
        if windowToShow.isMiniaturized {
            windowToShow.deminiaturize(nil)
        }
        NSApplication.shared.activate(ignoringOtherApps: true)
        windowToShow.makeKeyAndOrderFront(nil)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        Task { @MainActor in
            showMainWindow()
        }
        return true
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }
}
