import Foundation

class InputLanguageManager {
    static func parseLanguageCode(from output: String) -> String {
        if output.contains("Russian") {
            return "ru"
        }
        return "en"
    }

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
                return parseLanguageCode(from: output)
            }
        } catch {
            print("Error reading current input language: \(error)")
        }

        return "en"
    }
}
