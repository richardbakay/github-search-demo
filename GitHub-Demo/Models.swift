//
//  SearchResponse.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import Foundation

enum SearchError: Swift.Error, LocalizedError, Equatable {
    case noResults(String)

    var errorDescription: String? {
        switch self {
        case let .noResults(query): "No results found for expression '\(query)'"
        }
    }
}

nonisolated struct SearchResponse: Decodable {
    let totalCount: Int
    let items: [Repository]

    enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
        case items
    }
}

nonisolated struct Repository: Decodable, Hashable {
    let id: Int
    let name: String
    let description: String?
    let stargazersCount: Int
    let forksCount: Int
    let updatedAt: Date
    let createdAt: Date
    let htmlUrl: String
    let owner: Owner

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case stargazersCount = "stargazers_count"
        case forksCount = "forks_count"
        case updatedAt = "updated_at"
        case createdAt = "created_at"
        case htmlUrl = "html_url"
        case owner
    }
}

nonisolated struct Owner: Decodable, Hashable {
    let id: Int
    let login: String
    let avatarUrl: String

    enum CodingKeys: String, CodingKey {
        case id
        case login
        case avatarUrl = "avatar_url"
    }
}
