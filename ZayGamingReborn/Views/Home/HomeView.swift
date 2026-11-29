//
//  HomeView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI
import Combine
import Core

private nonisolated struct FavoriteRoute: Hashable {}

struct HomeView: View {

  @Environment(\.openURL) private var openURL

  let viewModel: HomeViewModel
  let makeDetailViewModel: (GameModel) -> GameDetailViewModel
  let makeFavoriteViewModel: () -> FavoriteGameViewModel

  private static let githubURL = URL(string: "https://github.com/fauzimaulanaid")!

  var body: some View {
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
        GameDetailView(viewModel: makeDetailViewModel(game))
      }
      .navigationDestination(for: FavoriteRoute.self) { _ in
        FavoriteGameView(viewModel: makeFavoriteViewModel())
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
    openURL(Self.githubURL)
  }

}

#if DEBUG
private struct PreviewHomeUseCase: HomeUseCase {

  enum Mode {
    case games
    case empty
    case failure
    case loading
  }

  let mode: Mode

  func getGames() -> AnyPublisher<[GameModel], Error> {
    switch mode {
    case .games:
      Just(Self.sampleGames)
        .setFailureType(to: Error.self)
        .eraseToAnyPublisher()
    case .empty:
      Just([])
        .setFailureType(to: Error.self)
        .eraseToAnyPublisher()
    case .failure:
      Fail(error: APIError.requestFailed(
        statusCode: 401,
        underlying: URLError(.userAuthenticationRequired)
      ))
      .eraseToAnyPublisher()
    case .loading:
      Empty(completeImmediately: false)
        .eraseToAnyPublisher()
    }
  }

  private static let samplePoster = "https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg"

  private static let sampleGames = [
    GameModel(
      id: 1,
      posterUrl: samplePoster,
      gameTitle: "Grand Theft Auto V",
      releaseDate: Date(timeIntervalSince1970: 1_379_376_000),
      rating: 4.47
    ),
    GameModel(
      id: 2,
      posterUrl: samplePoster,
      gameTitle: "The Witcher 3: Wild Hunt",
      releaseDate: Date(timeIntervalSince1970: 1_431_907_200),
      rating: 4.64
    ),
    GameModel(
      id: 3,
      posterUrl: samplePoster,
      gameTitle: "Upcoming Game",
      releaseDate: nil,
      rating: nil
    )
  ]

}

private struct PreviewHomeDetailUseCase: DetailUseCase {

  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error> {
    Empty(completeImmediately: false)
      .eraseToAnyPublisher()
  }

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    Just(true)
      .setFailureType(to: Error.self)
      .eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(true)
      .setFailureType(to: Error.self)
      .eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(false)
      .setFailureType(to: Error.self)
      .eraseToAnyPublisher()
  }

}

@MainActor
private func previewHomeView(_ mode: PreviewHomeUseCase.Mode) -> some View {
  NavigationStack {
    HomeView(
      viewModel: HomeViewModel(homeUseCase: PreviewHomeUseCase(mode: mode)),
      makeDetailViewModel: { game in
        GameDetailViewModel(game: game, detailUseCase: PreviewHomeDetailUseCase())
      },
      makeFavoriteViewModel: {
        FavoriteGameViewModel(favoriteUseCase: PreviewFavoriteUseCase(mode: .games))
      }
    )
  }
}

#Preview("Games") {
  previewHomeView(.games)
}

#Preview("Loading") {
  previewHomeView(.loading)
}

#Preview("Empty") {
  previewHomeView(.empty)
}

#Preview("Failed") {
  previewHomeView(.failure)
}
#endif
