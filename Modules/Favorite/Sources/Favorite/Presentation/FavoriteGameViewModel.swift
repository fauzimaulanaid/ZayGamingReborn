//
//  FavoriteGameViewModel.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import Combine
import CommonUI

public nonisolated struct FavoriteGameState: Equatable {

  public enum Phase: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
  }

  public var games: [GameModel] = []
  public var phase: Phase = .idle

  public init(games: [GameModel] = [], phase: Phase = .idle) {
    self.games = games
    self.phase = phase
  }

}

public nonisolated enum FavoriteGameAction {

  case onAppear
  case retryTapped
  case deleteSwiped(gameId: Int)

  case gameRemoved(gameId: Int)
  case gamesLoaded([GameModel])
  case loadingFailed(String)
  case loadingCompleted

}

@MainActor
@Observable
public final class FavoriteGameViewModel {

  @ObservationIgnored private let favoriteUseCase: FavoriteUseCase

  @ObservationIgnored private var cancellable: AnyCancellable?
  @ObservationIgnored private var deleteCancellable: AnyCancellable?

  public private(set) var state = FavoriteGameState()

  public init(favoriteUseCase: FavoriteUseCase) {
    self.favoriteUseCase = favoriteUseCase
  }

  public func send(_ action: FavoriteGameAction) {
    let prevPhase = state.phase
    state = Self.reduce(state, action)
    if prevPhase != .loading && state.phase == .loading {
      loadFavoriteGames()
    }
    if case .deleteSwiped(let id) = action {
      deleteFavoriteGame(gameId: id)
    }
  }

  public nonisolated static func reduce(_ state: FavoriteGameState, _ action: FavoriteGameAction) -> FavoriteGameState {
    var newState = state
    switch action {
    case .onAppear, .retryTapped:
      if state.phase != .loading {
        newState.phase = .loading
      }
    case .deleteSwiped:
      break
    case .gameRemoved(let id):
      newState.games.removeAll { $0.id == id }
    case .gamesLoaded(let games):
      newState.games = games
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

private extension FavoriteGameViewModel {

  func loadFavoriteGames() {
    cancellable = favoriteUseCase.getFavoriteGames()
      .sink(receiveCompletion: { [weak self] completion in
        switch completion {
        case .failure(let error): self?.send(.loadingFailed(error.localizedDescription))
        case .finished: self?.send(.loadingCompleted)
        }
      }, receiveValue: { [weak self] games in
        self?.send(.gamesLoaded(games))
      })
  }

  func deleteFavoriteGame(gameId id: Int) {
    deleteCancellable = favoriteUseCase.deleteGameFromFavorite(gameId: id)
      .sink(receiveCompletion: { _ in },
            receiveValue: { [weak self] _ in
        self?.send(.gameRemoved(gameId: id))
      })
  }

}
