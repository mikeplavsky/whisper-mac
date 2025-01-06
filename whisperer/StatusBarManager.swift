import SwiftUI

class StatusBarManager {
    private var statusItem: NSStatusItem
    private var onShowWindow: (() -> Void)?
    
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
            title: "Show Window",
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
}
