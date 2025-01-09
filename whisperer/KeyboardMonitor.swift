import Cocoa

class KeyboardMonitor {
    private var eventMonitor: Any?
    var onGlobeKeyPress: ((Bool) -> Void)?
    
    init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: .flagsChanged
        ) { [weak self] event in
            // Globe key has keyCode 63 (0x3F)
            if event.keyCode == 0x3F {
                let isControlPressed = event.modifierFlags.contains(.control)
                print("Globe pressed. Control pressed? \(isControlPressed)")
                self?.onGlobeKeyPress?(isControlPressed)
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