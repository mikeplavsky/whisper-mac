import SwiftUI

class StatusBarManager {
    private var statusItem: NSStatusItem
    private var onShowWindow: (() -> Void)?
    private var onClearAPIKey: (() -> Void)?
    
    init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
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
    
    func setRecording(_ isRecording: Bool) {
        if let button = statusItem.button {
            button.title = isRecording ? "🎙" : "🔈"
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
}
