import SwiftUI

class StatusBarManager {
    private var statusItem: NSStatusItem
    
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
        
        let quitItem = NSMenuItem(title: "Quit", 
                                action: #selector(NSApplication.terminate(_:)), 
                                keyEquivalent: "")
        menu.addItem(quitItem)
        
        statusItem.menu = menu
    }
    
    func setRecording(_ isRecording: Bool) {
        if let button = statusItem.button {
            button.title = isRecording ? "🎙" : "🔈"
        }
    }
}
