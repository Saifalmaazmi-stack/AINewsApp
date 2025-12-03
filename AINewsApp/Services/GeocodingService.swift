//
//  GeocodingService.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation
import CoreLocation
import MapKit

class GeocodingService: ObservableObject {
    static let shared = GeocodingService()
    
    private let geocoder = CLGeocoder()
    
    private init() {}
    
    func geocodeLocation(_ locationName: String) async throws -> CLLocationCoordinate2D {
        return try await withCheckedThrowingContinuation { continuation in
            geocoder.geocodeAddressString(locationName) { placemarks, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let placemark = placemarks?.first,
                      let location = placemark.location else {
                    continuation.resume(throwing: GeocodingError.locationNotFound)
                    return
                }
                
                continuation.resume(returning: location.coordinate)
            }
        }
    }
    
    func reverseGeocode(_ coordinate: CLLocationCoordinate2D) async throws -> String {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        return try await withCheckedThrowingContinuation { continuation in
            geocoder.reverseGeocodeLocation(location) { placemarks, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let placemark = placemarks?.first else {
                    continuation.resume(throwing: GeocodingError.reverseGeocodingFailed)
                    return
                }
                
                let locationName = [
                    placemark.locality,
                    placemark.administrativeArea,
                    placemark.country
                ].compactMap { $0 }.joined(separator: ", ")
                
                continuation.resume(returning: locationName)
            }
        }
    }
}

enum GeocodingError: Error, LocalizedError {
    case locationNotFound
    case reverseGeocodingFailed
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .locationNotFound:
            return "Location not found"
        case .reverseGeocodingFailed:
            return "Failed to get location name"
        case .networkError:
            return "Network error occurred"
        }
    }
}
