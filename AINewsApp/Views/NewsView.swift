//
//  NewsView.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import SwiftUI

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    @State private var showingFilters = false
    @State private var showingChat = false
    @State private var selectedArticle: NewsArticle?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                searchBarSection
                
                if showingFilters {
                    filterSection
                }
                
                newsContentSection
            }
            .navigationTitle("News")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.refreshNews()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .refreshable {
                viewModel.refreshNews()
            }
            .sheet(isPresented: $showingChat) {
                NavigationView {
                    ChatView()
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button("Done") {
                                    showingChat = false
                                }
                            }
                        }
                }
            }
            .sheet(item: $selectedArticle) { article in
                NavigationView {
                    NewsDetailView(article: article) {
                        selectedArticle = nil
                    }
                }
            }
            .overlay(
                // Floating Action Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showingChat.toggle()
                        }) {
                            Image(systemName: "message.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            )
        }
    }
    
    // MARK: - Search Bar Section
    private var searchBarSection: some View {
        HStack {
            searchField
            filterButton
        }
        .padding()
        .onTapGestureToHideKeyboard()
    }
    
    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search news...", text: $viewModel.searchQuery)
                .onSubmit {
                    viewModel.searchNews()
                }
            
            if !viewModel.searchQuery.isEmpty {
                clearSearchButton
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    private var clearSearchButton: some View {
        Button(action: {
            viewModel.clearSearch()
        }) {
            Image(systemName: "xmark.circle.fill")
                .foregroundColor(.secondary)
        }
    }
    
    private var filterButton: some View {
        Button(action: {
            showingFilters.toggle()
        }) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .foregroundColor(.blue)
        }
    }
    
    // MARK: - Filter Section
    private var filterSection: some View {
        FilterView(
            selectedLanguage: $viewModel.selectedLanguage,
            selectedCountry: $viewModel.selectedCountry,
            onLanguageChange: { language in
                viewModel.updateLanguage(language)
            },
            onCountryChange: { country in
                viewModel.updateCountry(country)
            }
        )
        .padding(.horizontal)
        .padding(.bottom)
    }
    
    // MARK: - News Content Section
    @ViewBuilder
    private var newsContentSection: some View {
        if viewModel.isLoading && viewModel.articles.isEmpty {
            loadingView
        } else if viewModel.articles.isEmpty {
            emptyStateView
        } else {
            newsListView
        }
    }
    
    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView("Loading news...")
            Spacer()
        }
    }
    
    private var emptyStateView: some View {
        VStack {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "newspaper")
                    .font(.system(size: 50))
                    .foregroundColor(.secondary)
                Text("No news found")
                    .font(.headline)
                    .foregroundColor(.secondary)
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
            }
            Spacer()
        }
    }
    
    private var newsListView: some View {
        List {
            ForEach(viewModel.articles) { article in
                NewsArticleRow(article: article) { selectedArticle in
                    print("Setting selectedArticle: \(selectedArticle.title)")
                    self.selectedArticle = selectedArticle
                }
                    .onAppear {
                        if article == viewModel.articles.last {
                            viewModel.loadMoreNews()
                        }
                    }
            }
            
            if viewModel.isLoading {
                loadingIndicator
            }
        }
        .listStyle(PlainListStyle())
    }
    
    private var loadingIndicator: some View {
        HStack {
            Spacer()
            ProgressView()
            Spacer()
        }
        .padding()
    }
}

struct NewsArticleRow: View {
    let article: NewsArticle
    let onTap: (NewsArticle) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
        VStack(alignment: .leading, spacing: 8) {
                    Text(article.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    
                    if let description = article.description {
                        Text(description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                    }
                    
                    HStack {
                        if let sourceName = article.sourceName {
                            Text(sourceName)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.blue)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .clipShape(Capsule())
                        }
                        
                        Spacer()
                        
                        if let pubDate = article.pubDate {
                            Text(formatDate(pubDate))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                if let imageUrl = article.imageUrl, let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            
            // Categories
            if let categories = article.category, !categories.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(categories.prefix(3)), id: \.self) { category in
                            Text(category)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.1))
                                .foregroundColor(.green)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        .onTapGesture {
            print("Article tapped: \(article.title)")
            onTap(article)
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'"
        
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .short
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        
        return dateString
    }
}

struct FilterView: View {
    @Binding var selectedLanguage: NewsLanguage
    @Binding var selectedCountry: NewsCountry?
    let onLanguageChange: (NewsLanguage) -> Void
    let onCountryChange: (NewsCountry?) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Filters")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Language")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(NewsLanguage.allCases, id: \.self) { language in
                            Button(action: {
                                selectedLanguage = language
                                onLanguageChange(language)
                            }) {
                                Text(language.displayName)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedLanguage == language ? Color.blue : Color(.systemGray5))
                                    .foregroundColor(selectedLanguage == language ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Country")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button(action: {
                            selectedCountry = nil
                            onCountryChange(nil)
                        }) {
                            Text("All Countries")
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(selectedCountry == nil ? Color.blue : Color(.systemGray5))
                                .foregroundColor(selectedCountry == nil ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        
                        ForEach(NewsCountry.allCases, id: \.self) { country in
                            Button(action: {
                                selectedCountry = country
                                onCountryChange(country)
                            }) {
                                Text(country.displayName)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedCountry == country ? Color.blue : Color(.systemGray5))
                                    .foregroundColor(selectedCountry == country ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NewsView()
}
