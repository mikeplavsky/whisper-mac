import Foundation

class InputLanguageManager {
    static func getCurrentInputLanguageCode() -> String {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        task.arguments = ["read", "com.apple.HIToolbox", "AppleSelectedInputSources"]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        
        do {
            try task.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8) {
                // Check for Russian input source
                if output.contains("Russian") {
                    return "ru"
                }
            }
        } catch {
            print("Error reading current input language: \(error)")
        }
        
        // Default to English
        return "en"
    }
}
