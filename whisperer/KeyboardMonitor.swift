import Cocoa

func isGlobeKeyPressed() -> Bool {
    let keyCode: Int32 = 0x3F  // Globe key code
    // Get the current keyboard state
    return CGEventSource.keyState(.hidSystemState, key: CGKeyCode(keyCode))
}

class KeyboardMonitor {
    private var eventMonitor: Any?
    var onGlobeKeyPress: ((Bool, Bool) -> Void)?

    init() {
        startMonitoring()
    }

    private func startMonitoring() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: .flagsChanged
        ) { [weak self] event in
            // Globe key has keyCode 63 (0x3F)
            if event.keyCode == 0x3F {
                let isGlobePressed = isGlobeKeyPressed()
                let isControlPressed = event.modifierFlags.contains(.control)
                print("Global, Control: \(isGlobePressed), \(isControlPressed)")
                self?.onGlobeKeyPress?(isGlobePressed, isControlPressed)
            }
        }
    }

    func stopMonitoring() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }

    deinit {
        stopMonitoring()
    }
}
