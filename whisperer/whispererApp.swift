//
//  whispererApp.swift
//  whisperer
//
//  Created by Mikhail Plavskii on 2025-01-04.
//

import SwiftUI

@main
struct whispererApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    if let window = NSApplication.shared.windows.first {
                        window.isReleasedWhenClosed = false
                        window.level = .floating
                        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
                        window.setFrame(NSRect(x: 0, y: 0, width: 200, height: 300), display: true)
                        window.center()
                        window.orderOut(nil)
                    }
                }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var window: NSWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApplication.shared.setActivationPolicy(.accessory)
        
        // Set up window delegate
        if let window = NSApplication.shared.windows.first {
            self.window = window
            window.delegate = self
        }
    }
    
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        // Hide the window instead of closing it
        sender.orderOut(nil)
        return false
    }
}
