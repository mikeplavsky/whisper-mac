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
                        window.setFrame(NSRect(x: 0, y: 0, width: 400, height: 500), display: true)
                        window.center()
                        window.orderOut(nil)  // Hide window initially
                    }
                }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApplication.shared.setActivationPolicy(.accessory)
    }
}
