import Foundation
import AppKit

enum CompletionError: Error {
    case invalidAPIKey
    case invalidResponse
    case networkError(Error)
    case serverError(String)
    case timeout
}

struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct CompletionRequest: Codable {
    let model: String
    let messages: [ChatMessage]
}

struct CompletionChoice: Codable {
    let message: ChatMessage
    let finishReason: String?
    
    enum CodingKeys: String, CodingKey {
        case message
        case finishReason = "finish_reason"
    }
}

struct CompletionResponse: Codable {
    let id: String
    let object: String
    let created: Int
    let model: String
    let choices: [CompletionChoice]
}

class CompletionService {
    private let apiKey: String
    private let model: String
    
    init(apiKey: String, model: String = "gpt-3.5-turbo") {
        self.apiKey = apiKey
        self.model = model
    }
    
    func complete(systemMessage: String, userMessage: String) async throws -> String {
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let messages = [
            ChatMessage(role: "system", content: systemMessage),
            ChatMessage(role: "user", content: userMessage)
        ]
        
        let completionRequest = CompletionRequest(model: model, messages: messages)
        request.httpBody = try JSONEncoder().encode(completionRequest)
        
        do {
            let (responseData, response) = try await withTimeout(seconds: 30) {
                try await URLSession.shared.data(for: request)
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw CompletionError.invalidResponse
            }
            
            if httpResponse.statusCode == 401 {
                throw CompletionError.invalidAPIKey
            }
            
            if !(200...299).contains(httpResponse.statusCode) {
                let errorString = String(data: responseData, encoding: .utf8) ?? "Unknown error"
                throw CompletionError.serverError(errorString)
            }
            
            let completion = try JSONDecoder().decode(CompletionResponse.self, from: responseData)
            guard let assistantMessage = completion.choices.first?.message else {
                throw CompletionError.invalidResponse
            }
            
            return assistantMessage.content
        } catch let error as CompletionError {
            throw error
        } catch is TimeoutError {
            throw CompletionError.timeout
        } catch {
            throw CompletionError.networkError(error)
        }
    }
}
