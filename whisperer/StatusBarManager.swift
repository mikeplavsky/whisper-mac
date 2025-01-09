import SwiftUI

class StatusBarManager {
    private var statusItem: NSStatusItem
    private var onShowWindow: (() -> Void)?
    private var onClearAPIKey: (() -> Void)?
    private var onProofreadToggled: ((Bool) -> Void)?
    private var onEditProofreadMessage: (() -> Void)?
    private var proofreadItem: NSMenuItem?
    private var isRecording: Bool = false

    init() {
        statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.title = "🔈"
            button.toolTip = "Whisperer is running"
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

        // Clear API Key item
        let clearAPIKeyItem = NSMenuItem(
            title: "Clear API Key",
            action: #selector(clearAPIKey),
            keyEquivalent: ""
        )
        clearAPIKeyItem.target = self
        menu.addItem(clearAPIKeyItem)

        // Proofread submenu
        let proofreadMenu = NSMenu()

        let proofreadItem = NSMenuItem(
            title: "Proofread",
            action: #selector(toggleProofread),
            keyEquivalent: ""
        )
        proofreadItem.target = self
        proofreadItem.state = .off
        self.proofreadItem = proofreadItem
        proofreadMenu.addItem(proofreadItem)

        let editProofreadMessageItem = NSMenuItem(
            title: "Edit Prompt",
            action: #selector(editProofreadMessage),
            keyEquivalent: ""
        )
        editProofreadMessageItem.target = self
        proofreadMenu.addItem(editProofreadMessageItem)

        let proofreadSubmenu = NSMenuItem(
            title: "Proofreading", action: nil, keyEquivalent: "")
        proofreadSubmenu.submenu = proofreadMenu
        menu.addItem(proofreadSubmenu)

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
            let isProofreading = proofreadItem?.state == .on

            if isRecording {
                button.title = "🎙"
            } else if isProofreading {
                button.title = "🖋"
            } else {
                button.title = "🔈"
            }
        }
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

    func setProofreadCallback(_ callback: @escaping (Bool) -> Void) {
        onProofreadToggled = callback
    }

    @objc private func toggleProofread() {
        guard let proofreadItem = proofreadItem else { return }
        proofreadItem.state = proofreadItem.state == .on ? .off : .on
        onProofreadToggled?(proofreadItem.state == .on)
        updateStatusBarIcon()
    }

    @objc private func editProofreadMessage() {
        onEditProofreadMessage?()
        onShowWindow?()
    }

    func setEditProofreadMessageCallback(_ callback: @escaping () -> Void) {
        onEditProofreadMessage = callback
    }
}
