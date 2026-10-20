//
//  HomeViewModel.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import Foundation
import Observation

struct HomeState: Equatable {

  var games: [GameModel] = []

}

@MainActor
@Observable
final class HomeViewModel {

  private(set) var state: HomeState

  init(state: HomeState = HomeState(games: GameModel.samples)) {
    self.state = state
  }

}
