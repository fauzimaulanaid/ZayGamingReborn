//
//  DetailInteractor.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 26/10/26.
//

import Foundation
import Combine

protocol DetailUseCase {
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error>

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error>

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

final class DetailInteractor: DetailUseCase {
  
  private let repository: GameRepositoryProtocol
  
  init(repository: GameRepositoryProtocol) {
    self.repository = repository
  }
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, any Error> {
    return repository.getGameDetail(gameId: id)
  }

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, any Error> {
    return repository.addGameToFavorite(game)
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return repository.deleteGameFromFavorite(gameId: id)
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return repository.isGameFavorite(gameId: id)
  }

}
