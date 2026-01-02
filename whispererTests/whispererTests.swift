//
//  whispererTests.swift
//  whispererTests
//
//  Created by Mikhail Plavskii on 2025-01-04.
//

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

// MARK: - Input Language Manager Tests

struct InputLanguageManagerTests {

    @Test func detectsRussianLanguage() {
        let output = """
        (
            {
                "KeyboardLayout Name" = "Russian";
                "InputSourceKind" = "Keyboard Layout";
            }
        )
        """
        let code = InputLanguageManager.parseLanguageCode(from: output)
        #expect(code == "ru")
    }

    @Test func defaultsToEnglishForNonRussian() {
        let output = """
        (
            {
                "KeyboardLayout Name" = "US";
                "InputSourceKind" = "Keyboard Layout";
            }
        )
        """
        let code = InputLanguageManager.parseLanguageCode(from: output)
        #expect(code == "en")
    }

    @Test func defaultsToEnglishForEmptyOutput() {
        let code = InputLanguageManager.parseLanguageCode(from: "")
        #expect(code == "en")
    }
}
