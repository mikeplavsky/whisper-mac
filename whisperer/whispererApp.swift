//
//  whispererApp.swift
//  whisperer
//
//  Created by Mikhail Plavskii on 2025-01-04.
//

import SwiftUI
import SwiftData
import OSLog

@main
struct whispererApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    let modelContainer: ModelContainer

    init() {
        do {
            let appSupportURL = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            let appDirectoryName = Bundle.main.bundleIdentifier ?? "whisperer"
            let appDirectoryURL = appSupportURL.appendingPathComponent(appDirectoryName, isDirectory: true)
            let storeURL = appDirectoryURL.appendingPathComponent("TranscriptionHistory.store")
            try FileManager.default.createDirectory(at: storeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let config = ModelConfiguration(url: storeURL)
            modelContainer = try ModelContainer(for: TranscriptionRecord.self, configurations: config)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup(id: "main") {
            ContentView(
                keyboardMonitor: appDelegate.keyboardMonitor,
                statusBarManager: appDelegate.statusBarManager
            )
            .background(
                OpenWindowActionCaptureView { openWindowAction in
                    Task { @MainActor in
                        appDelegate.setOpenWindowAction(openWindowAction)
                    }
                }
            )
        }
        .modelContainer(modelContainer)
    }
}

private struct OpenWindowActionCaptureView: View {
    @Environment(\.openWindow) private var openWindow
    let onCapture: (OpenWindowAction) -> Void

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .onAppear {
                onCapture(openWindow)
            }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "whisperer", category: "AppDelegate")
    var window: NSWindow?
    private var configuredWindowID: ObjectIdentifier?
    private var windowDelegateProxies: [ObjectIdentifier: WindowDelegateProxy] = [:]
    private var shouldStartHidden = true
    @MainActor private var openWindowAction: OpenWindowAction?
    let keyboardMonitor = KeyboardMonitor()
    let statusBarManager = StatusBarManager()

    @MainActor
    private func isMainWindowCandidate(_ window: NSWindow) -> Bool {
        if String(describing: type(of: window)) == "NSStatusBarWindow" {
            return false
        }

        // Status bar and menu windows should never be treated as our app UI.
        if window.level >= .statusBar {
            return false
        }

        // Our main window is a normal titled window; exclude borderless/system windows.
        if !window.styleMask.contains(.titled) {
            return false
        }

        return true
    }

    @MainActor
    private func findMainWindowCandidate(excluding excludedWindowIDs: Set<ObjectIdentifier> = []) -> NSWindow? {
        NSApplication.shared.windows.first { window in
            let windowID = ObjectIdentifier(window)
            return !excludedWindowIDs.contains(windowID) && isMainWindowCandidate(window)
        }
    }

    @MainActor
    private func waitForMainWindowCandidate(
        excluding excludedWindowIDs: Set<ObjectIdentifier> = [],
        attempts: Int,
        delayNanoseconds: UInt64
    ) async -> NSWindow? {
        for _ in 0..<attempts {
            if let window = findMainWindowCandidate(excluding: excludedWindowIDs) {
                return window
            }
            try? await Task.sleep(nanoseconds: delayNanoseconds)
        }
        return nil
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApplication.shared.setActivationPolicy(.accessory)
        statusBarManager.setShowWindowCallback { [weak self] in
            Task { @MainActor in
                self?.showMainWindow()
            }
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWindowWillCloseNotification(_:)),
            name: NSWindow.willCloseNotification,
            object: nil
        )
        Task { @MainActor in
            await configureInitialMainWindowIfPossible()
        }
        logger.info("Application did finish launching.")
    }

    @MainActor
    private func configureInitialMainWindowIfPossible() async {
        if let initialWindow = await waitForMainWindowCandidate(attempts: 10, delayNanoseconds: 50_000_000) {
            attachWindowIfNeeded(initialWindow)
        }
    }

    @MainActor
    func setOpenWindowAction(_ action: OpenWindowAction) {
        openWindowAction = action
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
        configureCloseInterception(for: window)
    }

    @MainActor
    private func configureCloseInterception(for window: NSWindow) {
        let windowID = ObjectIdentifier(window)
        if let existingProxy = windowDelegateProxies[windowID] {
            if window.delegate !== existingProxy {
                existingProxy.originalDelegate = window.delegate
                window.delegate = existingProxy
            }
            return
        }

        let proxy = WindowDelegateProxy(originalDelegate: window.delegate)
        windowDelegateProxies[windowID] = proxy
        window.delegate = proxy
    }

    @MainActor
    private func applyMainWindowCollectionBehavior(_ window: NSWindow) {
        window.collectionBehavior.formUnion([.canJoinAllSpaces, .fullScreenAuxiliary])
    }

    @MainActor
    func configureMainWindow(_ window: NSWindow) {
        window.level = .floating
        applyMainWindowCollectionBehavior(window)
        window.setFrame(NSRect(x: 0, y: 0, width: 200, height: 300), display: true)
        window.center()
        if shouldStartHidden {
            window.orderOut(nil)
        }
    }

    @MainActor
    func showMainWindow() {
        shouldStartHidden = false

        // Prefer the stored window reference if it looks like our real main window.
        if let storedWindow = window, isMainWindowCandidate(storedWindow) {
            showExistingWindow(storedWindow)
            return
        }

        if let existingMainWindow = findMainWindowCandidate() {
            showExistingWindow(existingMainWindow)
            return
        }

        logger.warning("Show requested, but no main window exists; attempting to open a new one.")
        guard let openWindowAction else {
            logger.error("OpenWindowAction is not available; cannot open a new window.")
            return
        }

        let existingWindowIDs = Set(NSApplication.shared.windows.map { ObjectIdentifier($0) })
        openWindowAction(id: "main")
        Task { @MainActor in
            if let newlyCreatedWindow = await waitForMainWindowCandidate(
                excluding: existingWindowIDs,
                attempts: 20,
                delayNanoseconds: 50_000_000
            ) {
                showExistingWindow(newlyCreatedWindow)
            } else if let anyMainWindow = findMainWindowCandidate() {
                showExistingWindow(anyMainWindow)
            } else {
                logger.error("Requested a new window, but no main window appeared.")
            }
        }
    }

    @MainActor
    private func showExistingWindow(_ windowToShow: NSWindow) {
        attachWindowIfNeeded(windowToShow)
        applyMainWindowCollectionBehavior(windowToShow)

        if windowToShow.isMiniaturized {
            windowToShow.deminiaturize(nil)
        }

        NSApp.unhide(nil)
        windowToShow.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        Task { @MainActor in
            showMainWindow()
        }
        return true
    }

    @objc private func handleWindowWillCloseNotification(_ notification: Notification) {
        guard let closingWindow = notification.object as? NSWindow else { return }
        Task { @MainActor in
            windowDelegateProxies.removeValue(forKey: ObjectIdentifier(closingWindow))
            if closingWindow === window {
                logger.info("Main window closed; clearing stored reference.")
                window = nil
                configuredWindowID = nil
            }
        }
    }
}
