//
//  GitHubNetworkService.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import Foundation
import GitHubNetworking

// MARK: - Search Repository

protocol GitHubNetworkServiceProtocol: Sendable {
    func searchForRepositories(query: String) async throws -> [Repository]
}

actor GitHubNetworkService: GitHubNetworkServiceProtocol {
    func searchForRepositories(query: String) async throws -> [Repository] {
        let response: SearchResponse = try await GitHubAPIClient.shared.get(.searchRepository(query: query))
        return response.items
    }
}
