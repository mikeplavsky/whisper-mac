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

class AppDelegate: NSObject, NSApplicationDelegate {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "whisperer", category: "AppDelegate")
    var window: NSWindow?
    private var configuredWindowID: ObjectIdentifier?
    private var windowDelegateProxies: [ObjectIdentifier: WindowDelegateProxy] = [:]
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
        installCloseInterception(on: window)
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
    private func installCloseInterception(on window: NSWindow) {
        let windowID = ObjectIdentifier(window)

        if let existingProxy = window.delegate as? WindowDelegateProxy {
            windowDelegateProxies[windowID] = existingProxy
        } else {
            let proxy = WindowDelegateProxy(originalDelegate: window.delegate)
            windowDelegateProxies[windowID] = proxy
            window.delegate = proxy
        }

        if let closeButton = window.standardWindowButton(.closeButton) {
            closeButton.target = self
            closeButton.action = #selector(closeButtonPressed(_:))
        }
    }

    @objc private func closeButtonPressed(_ sender: Any?) {
        let windowToHide = (sender as? NSButton)?.window ?? window
        windowToHide?.orderOut(nil)
    }

    @MainActor
    func showMainWindow() {
        let windowToShow = window ?? NSApplication.shared.windows.first ?? createMainWindow()

        attachWindowIfNeeded(windowToShow)
        if windowToShow.isMiniaturized {
            windowToShow.deminiaturize(nil)
        }
        windowToShow.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    @MainActor
    private func createMainWindow() -> NSWindow {
        logger.info("No existing windows found; creating a new main window.")

        let rootView = ContentView(
            keyboardMonitor: keyboardMonitor,
            statusBarManager: statusBarManager
        )
        let hostingView = NSHostingView(rootView: rootView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 200, height: 300),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Whisperer"
        window.contentView = hostingView
        self.window = window
        return window
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        Task { @MainActor in
            showMainWindow()
        }
        return true
    }
}
