//
//  GitHub_DemoApp.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import SwiftUI

@main
struct GitHub_DemoApp: App {
    struct Container {
        static let networkService: any GitHubNetworkServiceProtocol = GitHubNetworkService()
    }

    @State private var path = NavigationPath()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $path) {
                SearchView(
                    networkService: Container.networkService,
                    path: $path
                )
                .navigationDestination(for: [Repository].self) { repositories in
                    ResultListView(items: repositories, path: $path)
                }
                .navigationDestination(for: Repository.self) { model in
                    RepositoryDetailsView(model: model)
                }
            }
        }
    }
}

enum AppColors {
    static let appBackground = Color(red: 0.96, green: 0.90, blue: 0.80).opacity(0.5)
}
