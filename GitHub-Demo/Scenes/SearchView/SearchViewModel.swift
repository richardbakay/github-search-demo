//
//  ViewState.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import SwiftUI

@Observable
class SearchViewModel {
    enum ViewState {
        case loading
        case idle
    }

    var searchText: String = ""
    var showResultsView = false
    var viewState: ViewState = .idle
    var alertMessage: String?
    var isAlertVisible = false

    var isSearchEnabled: Bool { !searchText.isEmpty }
    private let networkService: any GitHubNetworkServiceProtocol

    init(networkService: any GitHubNetworkServiceProtocol) {
        self.networkService = networkService
    }

    @MainActor
    func performSearch() async throws -> [Repository] {
        viewState = .loading
        defer { viewState = .idle }

        do {
            let items = try await networkService.searchForRepositories(query: searchText)
                .sorted {
                    let result = $0.name.caseInsensitiveCompare($1.name)
                    return if result == .orderedSame {
                         $0.name < $1.name
                    } else {
                        result == .orderedAscending
                    }
                }
            if items.isEmpty {
                throw SearchError.noResults(searchText)
            }
            return items
        } catch {
            alertMessage = error.localizedDescription
            isAlertVisible = true
            throw error
        }
    }
}
