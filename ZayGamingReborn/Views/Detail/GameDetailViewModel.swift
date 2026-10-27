//
//  GameDetailViewModel.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 26/10/26.
//

import Foundation
import Combine

nonisolated struct GameDetailState: Equatable {

  enum Phase: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
  }

  let game: GameModel
  var detail: GameDetailModel?
  var phase: Phase = .idle
  var isFavorite = false

}

nonisolated enum GameDetailAction {

  case onAppear
  case retryTapped
  case favoriteTapped

  case favoriteChanged(Bool)
  case detailLoaded(GameDetailModel)
  case loadingFailed(String)
  case loadingCompleted

}

@MainActor
@Observable
final class GameDetailViewModel {

  @ObservationIgnored private let detailUseCase: DetailUseCase

  @ObservationIgnored private var cancellable: AnyCancellable?
  @ObservationIgnored private var favoriteCancellable: AnyCancellable?

  private(set) var state: GameDetailState

  init(game: GameModel, detailUseCase: DetailUseCase) {
    self.state = GameDetailState(game: game)
    self.detailUseCase = detailUseCase
  }

  func send(_ action: GameDetailAction) {
    let prevPhase = state.phase
    state = Self.reduce(state, action)
    if prevPhase != .loading && state.phase == .loading {
      loadDetail()
      loadFavoriteStatus()
    }
    if case .favoriteTapped = action {
      toggleFavorite()
    }
  }

  nonisolated static func reduce(_ state: GameDetailState, _ action: GameDetailAction) -> GameDetailState {
    var newState = state
    switch action {
    case .onAppear:
      if state.phase == .idle {
        newState.phase = .loading
      }
    case .retryTapped:
      if state.phase != .loading {
        newState.phase = .loading
      }
    case .favoriteTapped:
      break
    case .favoriteChanged(let isFavorite):
      newState.isFavorite = isFavorite
    case .detailLoaded(let detail):
      newState.detail = detail
      newState.phase = .loaded
    case .loadingFailed(let message):
      newState.phase = .failed(message)
    case .loadingCompleted:
      if state.phase == .loading {
        newState.phase = .loaded
      }
    }
    return newState
  }

}

private extension GameDetailViewModel {

  func loadDetail() {
    cancellable = detailUseCase.getGameDetail(gameId: state.game.id)
      .receive(on: DispatchQueue.main)
      .sink(receiveCompletion: { [weak self] completion in
        switch completion {
        case .failure(let error): self?.send(.loadingFailed(error.localizedDescription))
        case .finished: self?.send(.loadingCompleted)
        }
      }, receiveValue: { [weak self] detail in
        self?.send(.detailLoaded(detail))
      })
  }

  func loadFavoriteStatus() {
    favoriteCancellable = detailUseCase.isGameFavorite(gameId: state.game.id)
      .receive(on: DispatchQueue.main)
      .sink(receiveCompletion: { _ in },
            receiveValue: { [weak self] isFavorite in
        self?.send(.favoriteChanged(isFavorite))
      })
  }

  func toggleFavorite() {
    let willBeFavorite = !state.isFavorite
    let result = willBeFavorite
      ? detailUseCase.addGameToFavorite(state.game)
      : detailUseCase.deleteGameFromFavorite(gameId: state.game.id)
    favoriteCancellable = result
      .receive(on: DispatchQueue.main)
      .sink(receiveCompletion: { _ in },
            receiveValue: { [weak self] succeeded in
        if succeeded {
          self?.send(.favoriteChanged(willBeFavorite))
        }
      })
  }

}
