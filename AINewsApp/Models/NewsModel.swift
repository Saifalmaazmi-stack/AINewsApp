//
//  NewsModel.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation

struct NewsResponse: Codable {
    let status: String
    let totalResults: Int
    let results: [NewsArticle]
    let nextPage: String?
}

struct NewsArticle: Codable, Identifiable, Equatable {
    let id = UUID()
    let articleId: String?
    let title: String
    let link: String?
    let keywords: [String]?
    let creator: [String]?
    let videoUrl: String?
    let description: String?
    let content: String?
    let pubDate: String?
    let imageUrl: String?
    let sourceId: String?
    let sourceUrl: String?
    let sourceIcon: String?
    let sourcePriority: Int?
    let sourceName: String?
    let sourceDescription: String?
    let country: [String]?
    let category: [String]?
    let language: String?
    let predictedLocation: String?
    
    enum CodingKeys: String, CodingKey {
        case articleId = "article_id"
        case title, link, keywords, creator
        case videoUrl = "video_url"
        case description, content
        case pubDate = "pub_date"
        case imageUrl = "image_url"
        case sourceId = "source_id"
        case sourceUrl = "source_url"
        case sourceIcon = "source_icon"
        case sourcePriority = "source_priority"
        case sourceName = "source_name"
        case sourceDescription = "source_description"
        case country, category, language, predictedLocation
    }
}

enum NewsLanguage: String, CaseIterable {
    case english = "en"
    case arabic = "ar"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .arabic: return "العربية"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        }
    }
}

enum NewsCountry: String, CaseIterable {
    case us = "us"
    case gb = "gb"
    case ca = "ca"
    case au = "au"
    case de = "de"
    case fr = "fr"
    case es = "es"
    case it = "it"
    case jp = "jp"
    case kr = "kr"
    case cn = "cn"
    case india = "in"
    case br = "br"
    case mx = "mx"
    case ru = "ru"
    case sa = "sa"
    case ae = "ae"
    case eg = "eg"
    case tr = "tr"
    case ir = "ir"
    
    var displayName: String {
        switch self {
        case .us: return "United States"
        case .gb: return "United Kingdom"
        case .ca: return "Canada"
        case .au: return "Australia"
        case .de: return "Germany"
        case .fr: return "France"
        case .es: return "Spain"
        case .it: return "Italy"
        case .jp: return "Japan"
        case .kr: return "South Korea"
        case .cn: return "China"
        case .india: return "India"
        case .br: return "Brazil"
        case .mx: return "Mexico"
        case .ru: return "Russia"
        case .sa: return "Saudi Arabia"
        case .ae: return "UAE"
        case .eg: return "Egypt"
        case .tr: return "Turkey"
        case .ir: return "Iran"
        }
    }
}
