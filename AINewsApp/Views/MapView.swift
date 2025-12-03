//
//  MapView.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {
    let locationName: String
    let coordinate: CLLocationCoordinate2D?
    @State private var region: MKCoordinateRegion
    @State private var showingFullScreen = false
    
    init(locationName: String, coordinate: CLLocationCoordinate2D?) {
        self.locationName = locationName
        self.coordinate = coordinate
        
        if let coord = coordinate {
            self._region = State(initialValue: MKCoordinateRegion(
                center: coord,
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            ))
        } else {
            // Default to a generic location if no coordinate
            self._region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            ))
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Map Header
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.blue)
                
                Text(locationName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Button(action: {
                    showingFullScreen = true
                }) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .foregroundColor(.blue)
                        .font(.caption)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            
            // Map
            if let coordinate = coordinate {
                Map(coordinateRegion: $region, annotationItems: [MapAnnotation(coordinate: coordinate, title: locationName)]) { annotation in
                    MapPin(coordinate: annotation.coordinate, tint: .blue)
                }
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                // Fallback view when no coordinate is available
                VStack {
                    Image(systemName: "location.slash")
                        .font(.title2)
                        .foregroundColor(.gray)
                    Text("Location not found")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .sheet(isPresented: $showingFullScreen) {
            FullScreenMapView(
                locationName: locationName,
                coordinate: coordinate
            )
        }
    }
}

struct FullScreenMapView: View {
    let locationName: String
    let coordinate: CLLocationCoordinate2D?
    @Environment(\.dismiss) private var dismiss
    @State private var region: MKCoordinateRegion
    
    init(locationName: String, coordinate: CLLocationCoordinate2D?) {
        self.locationName = locationName
        self.coordinate = coordinate
        
        if let coord = coordinate {
            self._region = State(initialValue: MKCoordinateRegion(
                center: coord,
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            ))
        } else {
            self._region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            ))
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if let coordinate = coordinate {
                    Map(coordinateRegion: $region, annotationItems: [MapAnnotation(coordinate: coordinate, title: locationName)]) { annotation in
                        MapPin(coordinate: annotation.coordinate, tint: .blue)
                    }
                    .ignoresSafeArea()
                } else {
                    VStack {
                        Image(systemName: "location.slash")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        Text("Location not found")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(locationName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct MapAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let title: String
}

#Preview {
    VStack(spacing: 16) {
        MapView(
            locationName: "New York, USA",
            coordinate: CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)
        )
        
        MapView(
            locationName: "Location not found",
            coordinate: nil
        )
    }
    .padding()
}
