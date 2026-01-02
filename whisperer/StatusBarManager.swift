import SwiftUI
import OSLog

class StatusBarManager {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "whisperer", category: "StatusBarManager")
    private var statusItem: NSStatusItem
    private var onShowWindow: (() -> Void)?
    private var onClearAPIKey: (() -> Void)?
    private var isRecording: Bool = false
    private var isTranscribing: Bool = false

    init() {
        statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength)
        statusItem.isVisible = true

        if let button = statusItem.button {
            button.title = ""
            button.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "Whisperer")
            button.image?.isTemplate = true
            button.toolTip = "Whisperer is running"
        } else {
            logger.error("Status item button is nil; menu bar icon may not appear.")
        }

        setupMenu()
    }

    private func setupMenu() {
        let menu = NSMenu()

        // Show Window item
        let showWindowItem = NSMenuItem(
            title: "Show App",
            action: #selector(showWindow),
            keyEquivalent: ""
        )
        showWindowItem.target = self
        menu.addItem(showWindowItem)

        // Separator
        menu.addItem(NSMenuItem.separator())

        // Quit item
        let quitItem = NSMenuItem(
            title: "Quit",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: ""
        )
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    func setRecording(_ recording: Bool) {
        isRecording = recording
        updateStatusBarIcon()
    }

    private func updateStatusBarIcon() {
        if let button = statusItem.button {
            button.title = ""
            if isRecording {
                button.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "Recording")
            } else if isTranscribing {
                button.image = NSImage(systemSymbolName: "pencil", accessibilityDescription: "Transcribing")
            } else {
                button.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "Whisperer")
            }
            button.image?.isTemplate = true
        }
    }

    func setTranscribing(_ transcribing: Bool) {
        isTranscribing = transcribing
        updateStatusBarIcon()
    }

    func setShowWindowCallback(_ callback: @escaping () -> Void) {
        onShowWindow = callback
    }

    @objc private func showWindow() {
        onShowWindow?()
    }

    @objc private func clearAPIKey() {
        onClearAPIKey?()
    }

    func setClearAPIKeyCallback(_ callback: @escaping () -> Void) {
        onClearAPIKey = callback
    }
}
