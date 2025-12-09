//
//  SearchViewModelTests.swift
//  GitHub-DemoTests
//
//  Created by Richard Bakay on 2025.12.08.
//

import Testing
@testable import GitHub_Demo
import Foundation

@Suite("SearchViewModel Tests")
struct SearchViewModelTests {

    // MARK: - Mock Types
    actor MockNetworkService: GitHubNetworkServiceProtocol {
        var result: Result<[Repository], Error>

        init(result: Result<[Repository], Error>) {
            self.result = result
        }

        func searchForRepositories(query: String) async throws -> [Repository] {
            switch result {
            case .success(let repos): return repos
            case .failure(let err): throw err
            }
        }
    }

    // MARK: - Helpers
    func makeRepo(
        name: String = "TestRepo",
        stars: Int = 10,
        forks: Int = 3
    ) -> Repository {
        Repository(
            id: Int.random(in: 1...999),
            name: name,
            description: "Desc",
            stargazersCount: stars,
            forksCount: forks,
            updatedAt: Date(),
            createdAt: Date(),
            htmlUrl: "https://github.com/\(name)",
            owner: Owner(id: 1, login: "tester", avatarUrl: "https://avatars.com/1.png")
        )
    }

    // MARK: - Tests
    @Test("performSearch returns results and updates state")
    @MainActor
    func testSuccessfulSearch() async throws {
        let repo = makeRepo()
        let viewModel = SearchViewModel(networkService: MockNetworkService(result: .success([repo])))
        viewModel.searchText = "swift"

        let items = try await viewModel.performSearch()

        #expect(items.count == 1)
        #expect(items.first?.name == "TestRepo")
        #expect(viewModel.alertMessage == nil)
        #expect(viewModel.isAlertVisible == false)
        #expect(viewModel.viewState == .idle)
    }

    @Test("performSearch throws noResults and shows alert")
    @MainActor
    func testNoResults() async throws {
        let viewModel = SearchViewModel(networkService: MockNetworkService(result: .success([])))
        viewModel.searchText = "nothing"

        await #expect(throws: SearchError.noResults("nothing")) {
            _ = try await viewModel.performSearch()
        }

        #expect(viewModel.isAlertVisible == true)
        #expect(viewModel.alertMessage?.contains("No results") == true)
        #expect(viewModel.viewState == .idle)
    }

    @Test("performSearch propagates error and sets alert")
    @MainActor
    func testErrorPropagation() async throws {
        struct TestError: Error, LocalizedError {
            var errorDescription: String? { "Test error" }
        }

        let viewModel = SearchViewModel(networkService: MockNetworkService(result: .failure(TestError())))
        viewModel.searchText = "failcase"

        await #expect(throws: TestError.self) {
            _ = try await viewModel.performSearch()
        }

        #expect(viewModel.isAlertVisible == true)
        #expect(viewModel.alertMessage == "Test error")
        #expect(viewModel.viewState == .idle)
    }

    @Test("isSearchEnabled reflects searchText correctly")
    @MainActor
    func testIsSearchEnabled() {
        let viewModel = SearchViewModel(networkService: MockNetworkService(result: .success([])))

        #expect(viewModel.searchText == "")
        #expect(viewModel.isSearchEnabled == false)

        viewModel.searchText = "swift"
        #expect(viewModel.isSearchEnabled == true)

        viewModel.searchText = ""
        #expect(viewModel.isSearchEnabled == false)
    }

    @Test("performSearch sorts repositories alphabetically, case-insensitive")
    @MainActor
    func testSortingBehavior() async throws {
        let unsorted = [
            makeRepo(name: "zeta"),
            makeRepo(name: "Alpha"),
            makeRepo(name: "beta"),
            makeRepo(name: "alpha"),
            makeRepo(name: "Gamma")
        ]

        let viewModel = SearchViewModel(
            networkService: MockNetworkService(result: .success(unsorted))
        )
        viewModel.searchText = "test"

        let items = try await viewModel.performSearch()

        let expected = ["Alpha", "alpha", "beta", "Gamma", "zeta"]
        let actual = items.map { $0.name }

        #expect(actual == expected)
    }
}
