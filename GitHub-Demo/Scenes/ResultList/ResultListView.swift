//
//  ResultListView.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import SwiftUI

struct ResultListView: View {
    private enum Constants {
        enum Texts {
            static let resultsTitle = "Results"
            static let starIcon = "star.fill"
        }

        static let cellVerticalPadding: CGFloat = 4
        static let cellTitleSpacing: CGFloat = 4
        static let starSpacing: CGFloat = 4
    }

    private let viewModel: ResultListViewModel
    @Binding var path: NavigationPath

    var body: some View {
        List(viewModel.items, id: \.id) { repository in
            NavigationLink(value: repository) {
                cell(for: repository)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.appBackground)
        .navigationTitle(Constants.Texts.resultsTitle)
    }

    init(items: [Repository], path: Binding<NavigationPath>) {
        self.viewModel = .init(items: items)
        _path = path
    }

    private func cell(for repository: Repository) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.cellTitleSpacing) {
                Text(repository.name)
                    .font(.headline)

                if let description = repository.description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            HStack(spacing: Constants.starSpacing) {
                Text(String(repository.stargazersCount))
                    .font(.subheadline)

                Image(systemName: Constants.Texts.starIcon)
                    .foregroundColor(.yellow)
            }
        }
        .padding(.vertical, Constants.cellVerticalPadding)
    }
}

#Preview {
    NavigationStack {
        ResultListView(
            items: [
                .init(
                    id: 1,
                    name: "Test1",
                    description: "One awesome repo",
                    stargazersCount: 5,
                    forksCount: 100,
                    updatedAt: .now,
                    createdAt: .now,
                    htmlUrl: "",
                    owner: .init(id: 1, login: "TestOwner", avatarUrl: "")
                )
            ],
            path: .constant(NavigationPath())
        )
    }
}
