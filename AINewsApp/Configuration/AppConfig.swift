//
//  AppConfig.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation

struct AppConfig {
    // API Keys - Replace with your actual API keys
    static let openAIAPIKey = "<OPENAI_API_KEY>"
    static let newsDataAPIKey = "<NEWSDATA_API_KEY>"
    
    // API URLs
    static let openAIBaseURL = "https://api.openai.com/v1/chat/completions"
    static let newsDataBaseURL = "https://newsdata.io/api/1/news"
    
    // Default Settings
    static let defaultLanguage: NewsLanguage = .english
    static let defaultCountry: NewsCountry? = .us
    
    // OpenAI Settings
    static let openAIModel = "gpt-3.5-turbo"
    static let maxTokens = 500
    static let temperature = 0.7
    
    // News Settings
    static let articlesPerPage = 10
    static let maxArticles = 100
}

// MARK: - Environment Configuration
enum AppEnvironment {
    case development
    case production
    
    static var current: AppEnvironment {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }
}
