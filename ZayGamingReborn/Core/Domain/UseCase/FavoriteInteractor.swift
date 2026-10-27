//
//  FavoriteInteractor.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import Combine

protocol FavoriteUseCase {

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error>

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

final class FavoriteInteractor: FavoriteUseCase {

  private let repository: GameRepositoryProtocol

  init(repository: GameRepositoryProtocol) {
    self.repository = repository
  }

  func getFavoriteGames() -> AnyPublisher<[GameModel], any Error> {
    return repository.getFavoriteGames()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return repository.deleteGameFromFavorite(gameId: id)
  }

}
