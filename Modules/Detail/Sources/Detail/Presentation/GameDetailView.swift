//
//  GameDetailView.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import SwiftUI
import Combine
import Core
import CommonUI

public struct GameDetailView: View {

  @State private var viewModel: GameDetailViewModel

  public init(viewModel: GameDetailViewModel) {
    _viewModel = State(initialValue: viewModel)
  }

  public var body: some View {
    let state = viewModel.state
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        header(for: state.game)
        detailContent(for: state)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(16)
      .padding(.bottom, 16)
    }
    .onAppear { viewModel.send(.onAppear) }
    .hidesTabBar()
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        favoriteButton(isFavorite: state.isFavorite)
      }
    }
  }

  private func favoriteButton(isFavorite: Bool) -> some View {
    let title: LocalizedStringKey = isFavorite ? "Remove from Favorites" : "Add to Favorites"
    return Button { viewModel.send(.favoriteTapped) } label: {
      Label(title, systemImage: isFavorite ? "heart.fill" : "heart")
        .labelStyle(.iconOnly)
    }
    .tint(.pink)
  }

  private func header(for game: GameModel) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(spacing: 2) {
        Image(systemName: "star.fill")
          .foregroundStyle(.yellow)
          .accessibilityHidden(true)

        Text(game.ratingText)
          .font(.subheadline)
          .accessibilityLabel(game.ratingAccessibilityLabel)
      }

      PosterImage(url: game.posterURL)
        .frame(maxWidth: .infinity)
        .frame(height: 175)
        .padding(.top, 8)

      Text(game.gameTitle)
        .font(.system(size: 20, weight: .bold))
        .padding(.top, 8)

      Text(game.releaseDateText)
        .font(.caption2)
        .padding(.top, 4)
    }
  }

  @ViewBuilder
  private func detailContent(for state: GameDetailState) -> some View {
    switch (state.phase, state.detail) {
    case (_, let detail?):
      loadedContent(detail)
    case (.failed(let message), nil):
      ContentUnavailableView {
        Label("Unable to Load Details", systemImage: "wifi.exclamationmark")
      } description: {
        Text(verbatim: message)
      } actions: {
        Button("Try Again") { viewModel.send(.retryTapped) }
          .buttonStyle(.borderedProminent)
      }
      .padding(.top, 16)
    default:
      ProgressView("Loading game detail…")
        .controlSize(.large)
        .frame(maxWidth: .infinity)
        .padding(.top, 32)
    }
  }

  private func loadedContent(_ detail: GameDetailModel) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      JustifiedText(text: detail.description)
        .padding(.top, 8)

      section("Genres", detail.genres)
        .padding(.top, 16)
      section("Publishers", detail.publishers)
        .padding(.top, 8)
      section("Website", detail.website)
        .padding(.top, 8)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func section(_ title: LocalizedStringKey, _ value: String) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(title)
        .font(.system(size: 14, weight: .bold))
      Text(verbatim: value)
        .font(.system(size: 14))
    }
  }

}

#if DEBUG
private final class PreviewDetailUseCase: DetailUseCase {

  enum Mode {
    case loaded
    case failure
    case loading
  }

  let mode: Mode

  init(mode: Mode) {
    self.mode = mode
  }

  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error> {
    switch mode {
    case .loaded:
      Just(GameDetailModel(
        id: id,
        description: "An open world action game set in the sprawling state of San Andreas.",
        website: "http://www.rockstargames.com/V/",
        publishers: "Rockstar Games",
        genres: "Action, Adventure"
      ))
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
private func previewGameDetailView(_ mode: PreviewDetailUseCase.Mode) -> some View {
  NavigationStack {
    GameDetailView(viewModel: GameDetailViewModel(
      game: GameModel(
        id: 3498,
        posterUrl: "https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg",
        gameTitle: "Grand Theft Auto V",
        releaseDate: Date(timeIntervalSince1970: 1_379_376_000),
        rating: 4.47
      ),
      detailUseCase: PreviewDetailUseCase(mode: mode)
    ))
  }
}

#Preview("Loaded") {
  previewGameDetailView(.loaded)
}

#Preview("Loading") {
  previewGameDetailView(.loading)
}

#Preview("Failed") {
  previewGameDetailView(.failure)
}
#endif
