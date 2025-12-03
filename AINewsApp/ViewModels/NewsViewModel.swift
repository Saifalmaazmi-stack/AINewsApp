//
//  NewsViewModel.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation
import Combine

@MainActor
class NewsViewModel: ObservableObject {
    @Published var articles: [NewsArticle] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedLanguage: NewsLanguage = .english
    @Published var selectedCountry: NewsCountry? = .us
    @Published var searchQuery: String = ""
    @Published var isSearching: Bool = false
    
    private let newsAPIService = NewsAPIService.shared
    private var nextPageToken: String?
    private var hasMorePages = true
    
    init() {
        loadNews()
    }
    
    func loadNews() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        nextPageToken = nil
        hasMorePages = true
        
        Task {
            do {
                let response = try await newsAPIService.fetchNews(
                    language: selectedLanguage,
                    country: selectedCountry,
                    nextPageToken: nil
                )
                articles = response.results
                nextPageToken = response.nextPage
                hasMorePages = response.nextPage != nil
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func loadMoreNews() {
        guard !isLoading && hasMorePages, let nextPageToken = nextPageToken else { return }
        
        isLoading = true
        
        Task {
            do {
                let response = try await newsAPIService.fetchNews(
                    language: selectedLanguage,
                    country: selectedCountry,
                    nextPageToken: nextPageToken
                )
                articles.append(contentsOf: response.results)
                self.nextPageToken = response.nextPage
                hasMorePages = response.nextPage != nil
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func searchNews() {
        guard !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            loadNews()
            return
        }
        
        isSearching = true
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let response = try await newsAPIService.searchNews(
                    query: searchQuery,
                    language: selectedLanguage,
                    country: selectedCountry
                )
                articles = response.results
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func clearSearch() {
        searchQuery = ""
        isSearching = false
        loadNews()
    }
    
    func refreshNews() {
        loadNews()
    }
    
    func updateLanguage(_ language: NewsLanguage) {
        selectedLanguage = language
        loadNews()
    }
    
    func updateCountry(_ country: NewsCountry?) {
        selectedCountry = country
        loadNews()
    }
}
