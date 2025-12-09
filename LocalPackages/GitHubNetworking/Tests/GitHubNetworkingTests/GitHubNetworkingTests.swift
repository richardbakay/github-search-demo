//
//  GitHubAPIClient.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import Testing
@testable import GitHubNetworking
import Foundation

// MARK: - Test Suite
@Suite("GitHubNetworking Tests", .serialized)
struct GitHubNetworkingTests {
    @Test("GitHubAPIClient decodes a SearchResponse using mocked network")
    func testClientDecodesSearchResponse() async throws {
        let json = """
        {
          "total_count": 1
        }
        """
        MockURLProtocol.state.setStatusCode(200)
        MockURLProtocol.state.setResponseData(json.data(using: .utf8)!)

        let client = GitHubAPIClient(session: .mockSession)
        let response: SearchResponse = try await client.get(.searchRepository(query: "swift"))
        #expect(response.totalCount == 1)
    }

    @Test("GitHubAPIClient throws on non-200 response using mocked network")
    func testClientHandlesBadStatusCode() async throws {
        MockURLProtocol.state.setStatusCode(500)
        MockURLProtocol.state.setResponseData(Data())

        let client = GitHubAPIClient(session: .mockSession)

        await #expect(throws: URLError.self) {
            let _: SearchResponse = try await client.get(.searchRepository(query: "swift"))
        }
    }

    @Test("GithubEndpoint.searchRepository builds the correct URL")
    func testSearchRepositoryURL() {
        let endpoint = GithubEndpoint.searchRepository(query: "swift ui")
        let urlString = endpoint.urlString

        #expect(urlString == "https://api.github.com/search/repositories?q=swift%20ui")
        #expect(urlString.contains("q=swift%20ui"))
        #expect(urlString.hasPrefix("https://api.github.com"))
    }

    @Test("GitHubAPIClient throws DecodingError on empty response body")
    func testClientHandlesEmptyJSON() async throws {
        MockURLProtocol.state.setStatusCode(200)
        MockURLProtocol.state.setResponseData(Data()) // empty

        let client = GitHubAPIClient(session: .mockSession)

        await #expect(throws: DecodingError.self) {
            let _: SearchResponse = try await client.get(.searchRepository(query: "swift"))
        }
    }
}
