//
//  NewsAPIService.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation
import Combine

class NewsAPIService: ObservableObject {
    static let shared = NewsAPIService()
    
    private let baseURL = AppConfig.newsDataBaseURL
    private let apiKey = AppConfig.newsDataAPIKey
    
    private init() {}
    
    func fetchNews(language: NewsLanguage = .english, country: NewsCountry? = nil, nextPageToken: String? = nil) async throws -> NewsResponse {
        print("🔍 [NewsAPI] Starting fetchNews with language: \(language.rawValue), country: \(country?.rawValue ?? "nil"), nextPageToken: \(nextPageToken ?? "nil")")
        
        var components = URLComponents(string: baseURL)!
        
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "apikey", value: apiKey),
            URLQueryItem(name: "language", value: language.rawValue)
        ]
        
        if let country = country {
            queryItems.append(URLQueryItem(name: "country", value: country.rawValue))
        }
        
        // Only add page parameter if we have a nextPageToken
        if let nextPageToken = nextPageToken {
            queryItems.append(URLQueryItem(name: "page", value: nextPageToken))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            print("❌ [NewsAPI] Failed to create URL from components")
            throw APIError.invalidURL
        }
        
        print("🔍 [NewsAPI] Base URL: \(baseURL)")
        print("🔍 [NewsAPI] Final URL: \(url.absoluteString)")
        print("🔍 [NewsAPI] Making request...")
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        print("🔍 [NewsAPI] Received response")
        print("🔍 [NewsAPI] Data size: \(data.count) bytes")
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ [NewsAPI] Invalid response type")
            throw APIError.invalidResponse
        }
        
        print("🔍 [NewsAPI] HTTP Status Code: \(httpResponse.statusCode)")
        print("🔍 [NewsAPI] Response Headers: \(httpResponse.allHeaderFields)")
        
        guard httpResponse.statusCode == 200 else {
            print("❌ [NewsAPI] Invalid status code: \(httpResponse.statusCode)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("❌ [NewsAPI] Response body: \(responseString)")
            }
            throw APIError.invalidResponse
        }
        
        do {
            let newsResponse = try JSONDecoder().decode(NewsResponse.self, from: data)
            print("✅ [NewsAPI] Successfully decoded response with \(newsResponse.results.count) articles")
            return newsResponse
        } catch {
            print("❌ [NewsAPI] Decoding error: \(error)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("❌ [NewsAPI] Raw response: \(responseString)")
            }
            throw APIError.decodingError
        }
    }
    
    func searchNews(query: String, language: NewsLanguage = .english, country: NewsCountry? = nil) async throws -> NewsResponse {
        var components = URLComponents(string: baseURL)!
        
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "apikey", value: apiKey),
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "language", value: language.rawValue)
        ]
        
        if let country = country {
            queryItems.append(URLQueryItem(name: "country", value: country.rawValue))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        do {
            let newsResponse = try JSONDecoder().decode(NewsResponse.self, from: data)
            return newsResponse
        } catch {
            throw APIError.decodingError
        }
    }
}

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError:
            return "Failed to decode response"
        case .noData:
            return "No data received"
        }
    }
}
