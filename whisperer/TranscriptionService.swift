import Foundation
import AppKit

struct TranscriptionConfig {
    let url: String
    let apiKey: String
    let timeout: TimeInterval

    init(url: String, apiKey: String, timeout: TimeInterval = 10) {
        self.url = url
        self.apiKey = apiKey
        self.timeout = timeout
    }
}

enum Provider {
    case openAI
    case azure
    
    static func detect(from url: String) -> Provider {
        let lowercasedURL = url.lowercased()
        if lowercasedURL.contains("openai.com") {
            return .openAI
        } else if lowercasedURL.contains("azure") {
            return .azure
        }
        // Default to OpenAI if pattern doesn't match known providers
        return .openAI
    }
}

enum TranscriptionError: Error {
    case invalidAPIKey
    case invalidResponse
    case networkError(Error)
    case serverError(String)
    case timeout
}

struct TranscriptionResponse: Codable {
    let text: String
}

class TranscriptionService {
    static let transcriptionLanguage = "en"

    private let config: TranscriptionConfig

    init(config: TranscriptionConfig) {
        self.config = config
    }
    
    private func mimeType(for url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "m4a":
            return "audio/m4a"
        case "wav":
            return "audio/wav"
        case "mp3":
            return "audio/mpeg"
        default:
            return "application/octet-stream"
        }
    }

    func makeMultipartBody(audioFileURL: URL, boundary: String) throws -> Data {
        var data = Data()

        // Add audio file
        data.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        data.append(
            "Content-Disposition: form-data; name=\"file\"; filename=\"\(audioFileURL.lastPathComponent)\"\r\n"
                .data(using: .utf8)!)
        data.append("Content-Type: \(mimeType(for: audioFileURL))\r\n\r\n".data(using: .utf8)!)
        data.append(try Data(contentsOf: audioFileURL))

        // Add model parameter
        data.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        data.append(
            "Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(
                using: .utf8)!)
        data.append("gpt-4o-transcribe".data(using: .utf8)!)

        // Always ask the transcription API to interpret audio as English.
        data.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        data.append(
            "Content-Disposition: form-data; name=\"language\"\r\n\r\n".data(
                using: .utf8)!)
        data.append(Self.transcriptionLanguage.data(using: .utf8)!)

        // End boundary
        data.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        return data
    }

    func transcribe(audioFileURL: URL) async throws -> String {
        let url = URL(string: config.url)!
        var request = URLRequest(url: url)

        let boundary = UUID().uuidString
        request.httpMethod = "POST"

        // Set authentication header based on detected provider
        let provider = Provider.detect(from: config.url)
        switch provider {
        case .openAI:
            request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
        case .azure:
            // Azure OpenAI requires api-key header
            request.setValue(config.apiKey, forHTTPHeaderField: "api-key")
        }
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type")

        request.httpBody = try makeMultipartBody(audioFileURL: audioFileURL, boundary: boundary)

        do {
            let (responseData, response) = try await withTimeout(seconds: config.timeout) {
                try await URLSession.shared.data(for: request)
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                throw TranscriptionError.invalidResponse
            }

            if httpResponse.statusCode == 401 {
                throw TranscriptionError.invalidAPIKey
            }

            if !(200...299).contains(httpResponse.statusCode) {
                let errorString =
                    String(data: responseData, encoding: .utf8)
                    ?? "Unknown error"
                throw TranscriptionError.serverError(errorString)
            }

            let transcription = try JSONDecoder().decode(
                TranscriptionResponse.self, from: responseData)

            return transcription.text
        } catch let error as TranscriptionError {
            throw error
        } catch is TimeoutError {
            throw TranscriptionError.timeout
        } catch {
            throw TranscriptionError.networkError(error)
        }
    }
}

struct TimeoutError: Error {}

func withTimeout<T>(seconds: TimeInterval, operation: @escaping () async throws -> T) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask {
            try await operation()
        }
        
        group.addTask {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            throw TimeoutError()
        }
        
        let result = try await group.next()!
        group.cancelAll()
        return result
    }
}
