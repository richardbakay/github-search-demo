//
//  GitHubAPIClient.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import Foundation

struct SearchResponse: Decodable {
    let totalCount: Int

    enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
    }
}
