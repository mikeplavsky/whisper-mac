import Cocoa
import Carbon.HIToolbox

class KeyboardManager {
    /// Gets the key code for a character using the current keyboard layout
    
    static func typeText(_ text: String) {
           guard let source = CGEventSource(stateID: .hidSystemState) else {
               print("Failed to create event source")
               return
           }
        
           usleep(100000)
        
           for char in text {
               let unicodeString = String(char)
               // Convert to UTF16 array
               let utf16Array = Array(unicodeString.utf16)

               // Key down
               guard let eventDown = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true) else {
                   continue
               }
               utf16Array.withUnsafeBufferPointer { ptr in
                   if let baseAddress = ptr.baseAddress {
                       eventDown.keyboardSetUnicodeString(stringLength: utf16Array.count, unicodeString: baseAddress)
                   }
               }
               eventDown.post(tap: .cghidEventTap)

               // Key up
               guard let eventUp = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false) else {
                   continue
               }
               utf16Array.withUnsafeBufferPointer { ptr in
                   if let baseAddress = ptr.baseAddress {
                       eventUp.keyboardSetUnicodeString(stringLength: utf16Array.count, unicodeString: baseAddress)
                   }
               }
               eventUp.post(tap: .cghidEventTap)

           }
       }    /// Sends the specified text as keystrokes to the system.
}
