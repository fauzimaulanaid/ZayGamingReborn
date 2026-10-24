//
//  HomeViewModel.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import Foundation
import Combine

nonisolated struct HomeState: Equatable {
  
  enum Phase: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
  }

  var games: [GameModel] = []
  var phase: Phase = .idle

}

nonisolated enum HomeAction {
  
  case onAppear
  case retryTapped
  
  case gamesLoaded([GameModel])
  case loadingFailed(String)
  case loadingCompleted
  
}

@MainActor
@Observable
final class HomeViewModel {
  
  @ObservationIgnored private let homeUseCase: HomeUseCase
  
  @ObservationIgnored private var cancellable: AnyCancellable?
  
  private(set) var state = HomeState()
  
  init(homeUseCase: HomeUseCase) {
    self.homeUseCase = homeUseCase
  }

  func send(_ action: HomeAction) {
    let prevPhase = state.phase
    state = Self.reduce(state, action)
    if prevPhase != .loading && state.phase == .loading {
      loadGames()
    }
  }
  
  nonisolated static func reduce(_ state: HomeState, _ action: HomeAction) -> HomeState {
    var newState = state
    switch action {
    case .onAppear:
      if state.games.isEmpty && state.phase != .loading {
        newState.phase = .loading
      }
    case .retryTapped:
      if state.phase != .loading {
        newState.phase = .loading
      }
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

private extension HomeViewModel {
  
  func loadGames() {
    cancellable = homeUseCase.getGames()
      .receive(on: DispatchQueue.main)
      .sink(receiveCompletion: { [weak self] completion in
        switch completion {
        case .failure(let error): self?.send(.loadingFailed(error.localizedDescription))
        case .finished: self?.send(.loadingCompleted)
        }
      }, receiveValue: { [weak self] games in
        self?.send(.gamesLoaded(games))
      })
  }
  
}
