//
//  LocationPredictionService.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation
import Combine
import CoreLocation

class LocationPredictionService: ObservableObject {
    static let shared = LocationPredictionService()
    
    private let openAIService = OpenAIService.shared
    
    private init() {}
    
    func predictLocation(for article: NewsArticle) async throws -> String {
        let prompt = createLocationPredictionPrompt(for: article)
        return try await openAIService.sendMessage(prompt)
    }
    
    func predictLocationWithCoordinates(for article: NewsArticle) async throws -> LocationPredictionResult {
        let locationName = try await predictLocation(for: article)
        
        // Try to get coordinates for the location
        do {
            let coordinate = try await GeocodingService.shared.geocodeLocation(locationName)
            return LocationPredictionResult(
                location: locationName,
                coordinate: coordinate,
                confidence: 0.8,
                timestamp: Date()
            )
        } catch {
            // If geocoding fails, return the location name without coordinates
            return LocationPredictionResult(
                location: locationName,
                coordinate: nil,
                confidence: 0.6,
                timestamp: Date()
            )
        }
    }
    
    private func createLocationPredictionPrompt(for article: NewsArticle) -> String {
        var prompt = """
        Analyze the following news article and predict the primary location where this news is taking place. 
        Consider the title, description, content, and any location indicators.
        
        Return ONLY the location name in a simple format (e.g., "New York, USA" or "London, UK" or "Tokyo, Japan").
        If the location is unclear or the news is global, return "Global" or "International".
        
        Article Title: \(article.title)
        """
        
        if let description = article.description {
            prompt += "\nDescription: \(description)"
        }
        
        if let content = article.content {
            prompt += "\nContent: \(content)"
        }
        
        if let keywords = article.keywords, !keywords.isEmpty {
            prompt += "\nKeywords: \(keywords.joined(separator: ", "))"
        }
        
        if let country = article.country, !country.isEmpty {
            prompt += "\nCountry: \(country.joined(separator: ", "))"
        }
        
        prompt += "\n\nPlease provide the predicted location:"
        
        return prompt
    }
}

// MARK: - Location Prediction Models
struct LocationPredictionResult {
    let location: String
    let coordinate: CLLocationCoordinate2D?
    let confidence: Double
    let timestamp: Date
}

enum LocationPredictionError: Error, LocalizedError {
    case invalidArticle
    case predictionFailed
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidArticle:
            return "Invalid article data for location prediction"
        case .predictionFailed:
            return "Failed to predict location"
        case .networkError:
            return "Network error occurred during prediction"
        }
    }
}
