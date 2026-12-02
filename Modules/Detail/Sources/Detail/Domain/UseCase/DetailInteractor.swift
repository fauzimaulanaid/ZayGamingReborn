//
//  DetailInteractor.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 26/10/26.
//

import Foundation
import Combine
import CommonUI

public protocol DetailUseCase: AnyObject {

  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error>
  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error>
  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>
  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

public final class DetailInteractor: DetailUseCase {

  private let repository: GameDetailRepositoryProtocol

  public init(repository: GameDetailRepositoryProtocol) {
    self.repository = repository
  }

  public func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error> {
    repository.getGameDetail(gameId: id)
  }

  public func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    repository.addGameToFavorite(game)
  }

  public func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    repository.deleteGameFromFavorite(gameId: id)
  }

  public func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    repository.isGameFavorite(gameId: id)
  }

}
