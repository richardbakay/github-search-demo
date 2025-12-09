//
//  GitHubAPIClient.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import Foundation

public actor GitHubAPIClient: Sendable {
    public static let shared = GitHubAPIClient()
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func get<T: Decodable>(_ endpoint: GithubEndpoint) async throws -> T {
        guard let url = URL(string: endpoint.urlString) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode(T.self, from: data)
    }
}

public nonisolated enum GithubEndpoint: Sendable {
    case searchRepository(query: String)

    var urlString: String {
        switch self {
        case let .searchRepository(query):
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            return "https://api.github.com/search/repositories?q=\(encoded)"
        }
    }
}
