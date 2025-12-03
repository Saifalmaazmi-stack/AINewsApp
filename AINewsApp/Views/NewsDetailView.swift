//
//  NewsDetailView.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import SwiftUI
import CoreLocation

struct NewsDetailView: View {
    let article: NewsArticle
    let onDismiss: () -> Void
    @State private var showingWebView = false
    @State private var predictedLocation: String?
    @State private var predictedCoordinate: CLLocationCoordinate2D?
    @State private var isPredictingLocation = false
    @State private var locationError: String?
    @State private var hasPredictedLocation = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header Image
                if let imageUrl = article.imageUrl, let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(height: 250)
                    .clipped()
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    // Title
                    Text(article.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.leading)
                    
                    // Source and Date
                    HStack {
                        if let sourceName = article.sourceName {
                            Text(sourceName)
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .fontWeight(.medium)
                        }
                        
                        Spacer()
                        
                        if let pubDate = article.pubDate {
                            Text(formatDate(pubDate))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Location Widget
                    if hasPredictedLocation || isPredictingLocation || locationError != nil {
                        if let error = locationError {
                            LocationWidgetError(
                                error: error,
                                onRetry: predictLocation
                            )
                        } else {
                            LocationWidget(
                                location: predictedLocation ?? "",
                                coordinate: predictedCoordinate,
                                isLoading: isPredictingLocation,
                                onRetry: hasPredictedLocation ? predictLocation : nil
                            )
                        }
                    }
                    
                    // Description
                    if let description = article.description {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                    }
                    
                    // Content
                    if let content = article.content {
                        Text(content)
                            .font(.body)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                    }
                    
                    // Keywords
                    if let keywords = article.keywords, !keywords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Keywords")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            LazyVGrid(columns: [
                                GridItem(.adaptive(minimum: 100))
                            ], spacing: 8) {
                                ForEach(keywords, id: \.self) { keyword in
                                    Text(keyword)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.1))
                                        .foregroundColor(.blue)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                    
                    // Categories
                    if let categories = article.category, !categories.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Categories")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            LazyVGrid(columns: [
                                GridItem(.adaptive(minimum: 100))
                            ], spacing: 8) {
                                ForEach(categories, id: \.self) { category in
                                    Text(category)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.green.opacity(0.1))
                                        .foregroundColor(.green)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }
                
                // Read Full Article Button
                if let link = article.link {
                    Button(action: {
                        showingWebView = true
                    }) {
                        HStack {
                            Image(systemName: "safari")
                            Text("Read Full Article")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.bottom, 20)
                }
            }
            .padding(.horizontal)
        }
        .navigationTitle("Article Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Done") {
                    onDismiss()
                }
            }
        }
        .sheet(isPresented: $showingWebView) {
            if let link = article.link, let url = URL(string: link) {
                SafariView(url: url)
            }
        }
        .onAppear {
            predictLocation()
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'"
        
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .long
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        
        return dateString
    }
    
    private func predictLocation() {
        // Don't predict if we already have a location or are currently predicting
        guard !hasPredictedLocation && !isPredictingLocation else { return }
        
        isPredictingLocation = true
        locationError = nil
        
        Task {
            do {
                let result = try await LocationPredictionService.shared.predictLocationWithCoordinates(for: article)
                await MainActor.run {
                    self.predictedLocation = result.location
                    self.predictedCoordinate = result.coordinate
                    self.isPredictingLocation = false
                    self.hasPredictedLocation = true
                }
            } catch {
                await MainActor.run {
                    self.locationError = error.localizedDescription
                    self.isPredictingLocation = false
                }
            }
        }
    }
}

// Safari View for opening web links
import SafariServices

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

#Preview {
    NavigationView {
        NewsDetailView(article: NewsArticle(
            articleId: "1",
            title: "Sample News Article",
            link: "https://example.com",
            keywords: ["technology", "AI", "news"],
            creator: ["John Doe"],
            videoUrl: nil,
            description: "This is a sample news article description that provides more details about the content.",
            content: "This is the full content of the news article. It contains detailed information about the topic being discussed.",
            pubDate: "2025-09-30T10:30:00.000000Z",
            imageUrl: "https://picsum.photos/400/250",
            sourceId: "sample-source",
            sourceUrl: "https://example.com",
            sourceIcon: nil,
            sourcePriority: 1,
            sourceName: "Sample News",
            sourceDescription: "A sample news source",
            country: ["us"],
            category: ["technology", "science"],
            language: "en",
            predictedLocation: nil
        )) {
            // Preview dismiss action
        }
    }
}
