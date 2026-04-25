//
//  whispererTests.swift
//  whispererTests
//
//  Created by Mikhail Plavskii on 2025-01-04.
//

import Foundation
import Testing
@testable import whisperer

// MARK: - Provider Detection Tests

struct ProviderDetectionTests {

    @Test func detectsOpenAIFromURL() {
        let provider = Provider.detect(from: "https://api.openai.com/v1/audio/transcriptions")
        #expect(provider == .openAI)
    }

    @Test func detectsAzureFromURL() {
        let provider = Provider.detect(from: "https://myresource.azure.com/openai/deployments/whisper")
        #expect(provider == .azure)
    }

    @Test func detectsAzureCognitiveServices() {
        let provider = Provider.detect(from: "https://ai-incubation.cognitiveservices.azure.com/openai/deployments/gpt-4o-transcribe")
        #expect(provider == .azure)
    }

    @Test func defaultsToOpenAIForUnknownURL() {
        let provider = Provider.detect(from: "https://localhost:8080/transcribe")
        #expect(provider == .openAI)
    }
}

// MARK: - Transcription Request Tests

struct TranscriptionRequestTests {

    @Test func multipartBodyAlwaysSpecifiesEnglishLanguage() throws {
        let audioFileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("whisperer-test-\(UUID().uuidString).m4a")
        try Data("audio-data".utf8).write(to: audioFileURL)
        defer {
            try? FileManager.default.removeItem(at: audioFileURL)
        }

        let service = TranscriptionService(
            config: TranscriptionConfig(
                url: "https://api.openai.com/v1/audio/transcriptions",
                apiKey: "test-key"
            )
        )

        let body = try service.makeMultipartBody(audioFileURL: audioFileURL, boundary: "test-boundary")
        let bodyString = try #require(String(data: body, encoding: .utf8))

        #expect(bodyString.contains("Content-Disposition: form-data; name=\"language\"\r\n\r\nen\r\n--test-boundary--"))
        #expect(bodyString.contains("Content-Disposition: form-data; name=\"model\"\r\n\r\ngpt-4o-transcribe"))
        #expect(bodyString.contains("Content-Disposition: form-data; name=\"file\"; filename=\"\(audioFileURL.lastPathComponent)\""))
        #expect(bodyString.contains("audio-data"))
    }
}
