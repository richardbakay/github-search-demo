//
//  RepositoryDetailsView.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import SwiftUI

struct RepositoryDetailsView: View {
    private enum Constants {
        enum Texts {
            static let detailsTitle = "Details"

            static let githubHeader = "GitHub"
            static let openRepository = "Open Repository on GitHub"

            static let datesHeader = "Dates"
            static let createdLabel = "Created:"
            static let updatedLabel = "Updated:"

            static let statisticsHeader = "Statistics"
            static let starsLabel = "stars"
            static let forksLabel = "forks"
            static let starIcon = "star.fill"
            static let forkIcon = "tuningfork"

            static let repositoryHeader = "Repository"

            static let ownerHeader = "Owner"
            static let viewOwnerProfile = "View Owner Profile"
            static let githubBaseURL = "https://github.com/"
        }

        static let avatarSize: CGFloat = 60
        static let placeholderSize: CGFloat = 40
    }

    let viewModel: RepositoryDetailsViewModel

    var body: some View {
        List {
            repositorySection
            ownerSection
            statisticsSection
            datesSection
            linkSection
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.appBackground)
        .navigationTitle(Constants.Texts.detailsTitle)
    }

    // MARK: - Sections

    private var linkSection: some View {
        Section(header: Text(Constants.Texts.githubHeader)) {
            if let url = URL(string: viewModel.model.htmlUrl) {
                Link(Constants.Texts.openRepository, destination: url)
            }
        }
    }

    private var datesSection: some View {
        Section(header: Text(Constants.Texts.datesHeader)) {
            Text("\(Constants.Texts.createdLabel) \(viewModel.model.createdAt.formatted())")
            Text("\(Constants.Texts.updatedLabel) \(viewModel.model.updatedAt.formatted())")
        }
    }

    private var statisticsSection: some View {
        Section(header: Text(Constants.Texts.statisticsHeader)) {
            HStack {
                Image(systemName: Constants.Texts.starIcon)
                    .foregroundColor(.yellow)
                Text("\(viewModel.model.stargazersCount) \(Constants.Texts.starsLabel)")
            }

            HStack {
                Image(systemName: Constants.Texts.forkIcon)
                    .foregroundColor(.blue)
                Text("\(viewModel.model.forksCount) \(Constants.Texts.forksLabel)")
            }
        }
    }

    private var repositorySection: some View {
        Section(header: Text(Constants.Texts.repositoryHeader)) {
            Text(viewModel.model.name)
                .font(.title2)
                .bold()

            if let description = viewModel.model.description {
                Text(description)
                    .font(.body)
            }
        }
    }

    private var ownerSection: some View {
        Section(header: Text(Constants.Texts.ownerHeader)) {
            HStack {
                if let url = URL(string: viewModel.model.owner.avatarUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(
                                    width: Constants.avatarSize,
                                    height: Constants.avatarSize
                                )
                                .clipShape(Circle())

                        default:
                            ProgressView()
                                .frame(
                                    width: Constants.placeholderSize,
                                    height: Constants.placeholderSize
                                )
                        }
                    }
                }

                VStack(alignment: .leading) {
                    Text(viewModel.model.owner.login)
                        .font(.headline)

                    if let ownerURL = URL(string: "\(Constants.Texts.githubBaseURL)\(viewModel.model.owner.login)") {
                        Link(Constants.Texts.viewOwnerProfile, destination: ownerURL)
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }

    init(model: Repository) {
        viewModel = .init(model: model)
    }
}

#Preview {
    NavigationStack {
        RepositoryDetailsView(
            model: .init(
                id: .init(),
                name: "Test1",
                description: "One awesome repo",
                stargazersCount: 5,
                forksCount: 3,
                updatedAt: .now,
                createdAt: .now,
                htmlUrl: "https://github.com",
                owner: .init(
                    id: .init(),
                    login: "TestOwner",
                    avatarUrl: "https://avatars.githubusercontent.com/u/1"
                )
            )
        )
    }
}
