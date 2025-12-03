//
//  LocationWidget.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import SwiftUI
import CoreLocation

struct LocationWidget: View {
    let location: String
    let coordinate: CLLocationCoordinate2D?
    let isLoading: Bool
    let onRetry: (() -> Void)?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
                
                Text("Location")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                } else if onRetry != nil {
                    Button(action: {
                        onRetry?()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.blue)
                            .font(.title3)
                    }
                }
            }
            
            if isLoading {
                HStack {
                    Text("Predicting location...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                VStack(spacing: 8) {
                    Text(location)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    
                    // Map View
                    MapView(locationName: location, coordinate: coordinate)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct LocationWidgetError: View {
    let error: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "location.slash")
                    .foregroundColor(.red)
                    .font(.title2)
                
                Text("Location")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: onRetry) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.blue)
                        .font(.title3)
                }
            }
            
            Text("Failed to predict location")
                .font(.subheadline)
                .foregroundColor(.red)
            
            Text(error)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    VStack(spacing: 16) {
        LocationWidget(
            location: "New York, USA",
            coordinate: CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060),
            isLoading: false,
            onRetry: nil
        )
        
        LocationWidget(
            location: "",
            coordinate: nil,
            isLoading: true,
            onRetry: nil
        )
        
        LocationWidgetError(
            error: "Network connection failed",
            onRetry: {}
        )
    }
    .padding()
}
