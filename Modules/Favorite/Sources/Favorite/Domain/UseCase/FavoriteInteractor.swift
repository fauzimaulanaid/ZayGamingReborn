//
//  FavoriteInteractor.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import Combine
import CommonUI

public protocol FavoriteUseCase: AnyObject {

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error>
  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

public final class FavoriteInteractor: FavoriteUseCase {

  private let repository: FavoriteRepositoryProtocol

  public init(repository: FavoriteRepositoryProtocol) {
    self.repository = repository
  }

  public func getFavoriteGames() -> AnyPublisher<[GameModel], Error> {
    repository.getFavoriteGames()
  }

  public func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    repository.deleteGameFromFavorite(gameId: id)
  }

}
