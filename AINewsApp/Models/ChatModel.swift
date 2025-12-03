//
//  ChatModel.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation

struct ChatMessage: Identifiable, Codable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
    let newsArticles: [NewsArticle]?
    
    init(content: String, isUser: Bool, newsArticles: [NewsArticle]? = nil) {
        self.content = content
        self.isUser = isUser
        self.timestamp = Date()
        self.newsArticles = newsArticles
    }
}

struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let maxTokens: Int
    let temperature: Double
    
    enum CodingKeys: String, CodingKey {
        case model, messages
        case maxTokens = "max_tokens"
        case temperature
    }
}

struct OpenAIResponse: Codable {
    let choices: [OpenAIChoice]
}

struct OpenAIChoice: Codable {
    let message: OpenAIMessage
}
