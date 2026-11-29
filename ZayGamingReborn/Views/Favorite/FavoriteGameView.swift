//
//  FavoriteGameView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import SwiftUI
import Combine
import Core

struct FavoriteGameView: View {

  @State private var viewModel: FavoriteGameViewModel

  init(viewModel: FavoriteGameViewModel) {
    _viewModel = State(initialValue: viewModel)
  }

  var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color(.systemGroupedBackground))
      .navigationTitle("Your Favorite Games")
      .navigationBarTitleDisplayMode(.inline)
      .onAppear { viewModel.send(.onAppear) }
      .hidesTabBar()
  }

  @ViewBuilder
  private var content: some View {
    let state = viewModel.state
    switch (state.phase, state.games.isEmpty) {
    case (.idle, _), (.loading, true):
      ProgressView()
    case (.failed(let message), true):
      ContentUnavailableView {
        Label("Unable to Load Favorites", systemImage: "exclamationmark.triangle")
      } description: {
        Text(verbatim: message)
      } actions: {
        Button("Try Again") { viewModel.send(.retryTapped) }
          .buttonStyle(.borderedProminent)
      }
    case (.loaded, true):
      ContentUnavailableView(
        "No Favorite Games",
        systemImage: "heart",
        description: Text("Games you add to favorites will appear here.")
      )
    default:
      gameList(state.games)
    }
  }

  private func gameList(_ games: [GameModel]) -> some View {
    List {
      ForEach(games) { game in
        NavigationLink(value: game) {
          GameRow(game: game)
        }
        .buttonStyle(.plain)
        .navigationLinkIndicatorVisibility(.hidden)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
          Button(role: .destructive) {
            viewModel.send(.deleteSwiped(gameId: game.id))
          } label: {
            Label("Remove from Favorites", systemImage: "trash")
          }
        }
      }
    }
    .listStyle(.plain)
    .scrollContentBackground(.hidden)
  }

}

#if DEBUG
struct PreviewFavoriteUseCase: FavoriteUseCase {

  enum Mode {
    case games
    case empty
    case failure
  }

  let mode: Mode

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error> {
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
      Fail(error: DatabaseError.invalidInstance)
        .eraseToAnyPublisher()
    }
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(true)
      .setFailureType(to: Error.self)
      .eraseToAnyPublisher()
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
    )
  ]

}

@MainActor
private func previewFavoriteGameView(_ mode: PreviewFavoriteUseCase.Mode) -> some View {
  NavigationStack {
    FavoriteGameView(
      viewModel: FavoriteGameViewModel(favoriteUseCase: PreviewFavoriteUseCase(mode: mode))
    )
    .navigationDestination(for: GameModel.self) { game in
      Text(game.gameTitle)
    }
  }
}

#Preview("Games") {
  previewFavoriteGameView(.games)
}

#Preview("Empty") {
  previewFavoriteGameView(.empty)
}

#Preview("Failed") {
  previewFavoriteGameView(.failure)
}
#endif
