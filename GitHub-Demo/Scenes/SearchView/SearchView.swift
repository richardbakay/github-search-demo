//
//  SearchView.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import SwiftUI

struct SearchView: View {
    private enum Constants {
        enum Texts {
            static let title = "GitHub Search"
            static let searchPlaceholder = "Search"
            static let loading = "Loading..."
            static let searchButton = "Search"
            static let errorFallback = "Error"
            static let ok = "OK"
            static let clearIcon = "xmark.circle.fill"
        }

        static let entryFieldPadding: CGFloat = 12
        static let clearButtonTrailingPadding: CGFloat = 8

        static let entryFieldCornerRadius: CGFloat = 10
        static let entryFieldShadowOpacity: Double = 0.1
        static let entryFieldShadowRadius: CGFloat = 4
        static let entryFieldShadowX: CGFloat = 0
        static let entryFieldShadowY: CGFloat = 2

        static let buttonHeight: CGFloat = 44
        static let buttonCornerRadius: CGFloat = 14

        static let gradientStartOpacity: Double = 0.9
        static let buttonShadowOpacity: Double = 0.3
        static let buttonShadowRadius: CGFloat = 6
        static let buttonShadowY: CGFloat = 3

        static let disabledOpacity: Double = 0.5
    }

    @Bindable var viewModel: SearchViewModel
    @Binding var path: NavigationPath

    var body: some View {
        VStack {
            Text(Constants.Texts.title)
                .font(.system(.title, weight: .black))

            entryField

            searchButton
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.appBackground)
        .onTapGesture { hideKeyboard() }
        .alert(
            viewModel.alertMessage ?? Constants.Texts.errorFallback,
            isPresented: $viewModel.isAlertVisible
        ) {
            Button(Constants.Texts.ok, role: .cancel) { }
        }
    }

    private var entryField: some View {
        HStack {
            TextField(Constants.Texts.searchPlaceholder, text: $viewModel.searchText)
                .padding(Constants.entryFieldPadding)

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: Constants.Texts.clearIcon)
                        .foregroundColor(.gray)
                        .padding(.trailing, Constants.clearButtonTrailingPadding)
                }
                .buttonStyle(.plain)
            }
        }
        .background(Color.white)
        .cornerRadius(Constants.entryFieldCornerRadius)
        .shadow(
            color: .black.opacity(Constants.entryFieldShadowOpacity),
            radius: Constants.entryFieldShadowRadius,
            x: Constants.entryFieldShadowX,
            y: Constants.entryFieldShadowY
        )
        .padding([.horizontal, .bottom])
    }

    private var searchButton: some View {
        Group {
            if viewModel.viewState == .loading {
                HStack {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.black)
                    Text(Constants.Texts.loading)
                }
                .frame(height: Constants.buttonHeight)
                .frame(maxWidth: .infinity)
            } else {
                Button {
                    Task {
                        let items = try await viewModel.performSearch()
                        path.append(items)
                    }
                } label: {
                    Text(Constants.Texts.searchButton)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.buttonHeight)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color.blue.opacity(Constants.gradientStartOpacity),
                                    Color.blue
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(Constants.buttonCornerRadius)
                        .shadow(
                            color: .blue.opacity(Constants.buttonShadowOpacity),
                            radius: Constants.buttonShadowRadius,
                            y: Constants.buttonShadowY
                        )
                }
                .disabled(!viewModel.isSearchEnabled)
                .opacity(viewModel.isSearchEnabled ? 1.0 : Constants.disabledOpacity)
            }
        }
        .padding(.horizontal)
    }

    init(
        networkService: any GitHubNetworkServiceProtocol,
        path: Binding<NavigationPath>
    ) {
        self.viewModel = .init(networkService: networkService)
        _path = path
    }
}

private struct MockGitHubNetworkServiceProtocol: GitHubNetworkServiceProtocol {
    func searchForRepositories(query: String) async throws -> [Repository] {
        []
    }
}

#Preview {
    NavigationStack {
        SearchView(
            networkService: MockGitHubNetworkServiceProtocol(),
            path: .constant(NavigationPath())
        )
    }
}

