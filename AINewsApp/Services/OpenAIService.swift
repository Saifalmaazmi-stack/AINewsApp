//
//  OpenAIService.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation
import Combine

class OpenAIService: ObservableObject {
    static let shared = OpenAIService()
    
    private let baseURL = AppConfig.openAIBaseURL
    private let apiKey = AppConfig.openAIAPIKey
    
    private init() {}
    
    func sendMessage(_ message: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let openAIRequest = OpenAIRequest(
            model: AppConfig.openAIModel,
            messages: [
                OpenAIMessage(role: "system", content: "You are a helpful AI assistant. Provide concise and helpful responses."),
                OpenAIMessage(role: "user", content: message)
            ],
            maxTokens: AppConfig.maxTokens,
            temperature: AppConfig.temperature
        )
        
        do {
            request.httpBody = try JSONEncoder().encode(openAIRequest)
        } catch {
            throw APIError.decodingError
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        do {
            let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
            return openAIResponse.choices.first?.message.content ?? "Sorry, I couldn't generate a response."
        } catch {
            throw APIError.decodingError
        }
    }
}
