//
//  HomeView.swift
//  Home
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI
import Combine
import Core
import CommonUI

private let githubURL = URL(string: "https://github.com/fauzimaulanaid")!

private nonisolated struct FavoriteRoute: Hashable {}

public struct HomeView<DetailContent: View, FavoriteContent: View>: View {

  @Environment(\.openURL) private var openURL

  @State private var viewModel: HomeViewModel
  private let makeDetailView: (GameModel) -> DetailContent
  private let makeFavoriteView: () -> FavoriteContent

  public init(
    viewModel: HomeViewModel,
    @ViewBuilder makeDetailView: @escaping (GameModel) -> DetailContent,
    @ViewBuilder makeFavoriteView: @escaping () -> FavoriteContent
  ) {
    _viewModel = State(initialValue: viewModel)
    self.makeDetailView = makeDetailView
    self.makeFavoriteView = makeFavoriteView
  }

  public var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color(.systemGroupedBackground))
      .navigationTitle("Zay Gaming")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItemGroup(placement: .topBarTrailing) {
          Button("Open Github", systemImage: "globe", action: openGithub)
          NavigationLink(value: FavoriteRoute()) {
            Label("Navigate to Favorite", systemImage: "heart.fill")
          }
        }
      }
      .onAppear { viewModel.send(.onAppear) }
      .navigationDestination(for: GameModel.self) { game in
        makeDetailView(game)
      }
      .navigationDestination(for: FavoriteRoute.self) { _ in
        makeFavoriteView()
      }
  }

  @ViewBuilder
  private var content: some View {
    let state = viewModel.state
    switch (state.phase, state.games.isEmpty) {
    case (.idle, _), (.loading, true):
      ProgressView("Loading games…")
    case (.failed(let message), true):
      ContentUnavailableView {
        Label("Unable to Load Games", systemImage: "wifi.exclamationmark")
      } description: {
        Text(verbatim: message)
      } actions: {
        Button("Try Again") { viewModel.send(.retryTapped) }
          .buttonStyle(.borderedProminent)
      }
    case (.loaded, true):
      ContentUnavailableView(
        "No Games",
        systemImage: "gamecontroller",
        description: Text("There are no games to show right now.")
      )
    default:
      gameList(state.games)
    }
  }

  private func gameList(_ games: [GameModel]) -> some View {
    ScrollView {
      LazyVStack(spacing: 16) {
        ForEach(games) { game in
          NavigationLink(value: game) {
            GameRow(game: game)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 8)
    }
  }

  private func openGithub() {
    openURL(githubURL)
  }

}
