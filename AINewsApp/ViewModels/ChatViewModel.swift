//
//  ChatViewModel.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var currentMessage: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let openAIService = OpenAIService.shared
    private let newsAPIService = NewsAPIService.shared
    
    init() {
        // Add welcome message
        messages.append(ChatMessage(content: "Hello! I'm your AI assistant. How can I help you today?", isUser: false))
    }
    
    func sendMessage() {
        guard !currentMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = ChatMessage(content: currentMessage, isUser: true)
        messages.append(userMessage)
        
        let messageToSend = currentMessage
        currentMessage = ""
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Check if the message is asking for news
                let lowercasedMessage = messageToSend.lowercased()
                let isNewsRequest = newsKeywords.contains { lowercasedMessage.contains($0) }
                
                var newsArticles: [NewsArticle] = []
                var newsContext: String = ""
                
                // Fetch news if it's a news request
                if isNewsRequest {
                    do {
                        // Extract search query if present (e.g., "news about technology")
                        let searchQuery = extractSearchQuery(from: messageToSend)
                        
                        if !searchQuery.isEmpty && searchQuery != messageToSend.lowercased() {
                            // Search for specific news
                            let newsResponse = try await newsAPIService.searchNews(query: searchQuery)
                            newsArticles = Array(newsResponse.results.prefix(5)) // Limit to 5 articles
                        } else {
                            // Fetch general news
                            let newsResponse = try await newsAPIService.fetchNews()
                            newsArticles = Array(newsResponse.results.prefix(5)) // Limit to 5 articles
                        }
                        
                        // Create context for OpenAI
                        if !newsArticles.isEmpty {
                            newsContext = "\n\nHere are the latest news articles:\n"
                            newsContext += newsArticles.enumerated().map { index, article in
                                "\(index + 1). \(article.title)" + (article.description.map { "\n   \($0)" } ?? "")
                            }.joined(separator: "\n\n")
                            newsContext += "\n\nPlease summarize and discuss these news articles in your response."
                        }
                    } catch {
                        // If news fetch fails, continue without news
                        print("Failed to fetch news: \(error)")
                    }
                }
                
                // Send message to OpenAI with news context
                let messageWithContext = messageToSend + newsContext
                let response = try await openAIService.sendMessage(messageWithContext)
                
                // Create AI message with news articles if available
                let aiMessage = ChatMessage(content: response, isUser: false, newsArticles: newsArticles.isEmpty ? nil : newsArticles)
                messages.append(aiMessage)
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private let newsKeywords = ["news", "latest", "headlines", "articles", "stories", "what's happening", "current events", "breaking"]
    
    private func extractSearchQuery(from message: String) -> String {
        let lowercased = message.lowercased()
        let prefixes = ["news about", "news on", "latest news about", "latest news on", "headlines about", "articles about"]
        
        for prefix in prefixes {
            if lowercased.contains(prefix) {
                if let range = lowercased.range(of: prefix) {
                    let query = String(message[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                    if !query.isEmpty {
                        return query
                    }
                }
            }
        }
        
        // If message contains specific keywords, extract them
        let keywords = message.lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { word in
                !newsKeywords.contains(word) && 
                word.count > 3 &&
                !["the", "what", "show", "me", "get", "find", "search"].contains(word)
            }
            .joined(separator: " ")
        
        return keywords
    }
    
    func clearChat() {
        messages.removeAll()
        messages.append(ChatMessage(content: "Hello! I'm your AI assistant. How can I help you today?", isUser: false))
    }
}
