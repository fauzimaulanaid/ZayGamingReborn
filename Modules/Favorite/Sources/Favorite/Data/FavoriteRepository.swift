//
//  FavoriteRepository.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import Combine
import Core
import CommonUI

public protocol FavoriteRepositoryProtocol: AnyObject {

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error>
  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error>
  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>
  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

public final class FavoriteRepository: FavoriteRepositoryProtocol, Repository {

  public typealias Request = Any
  public typealias Response = [GameModel]

  private let locale: FavoriteLocaleDataSourceProtocol
  private let transformer: FavoriteGameTransformer

  public init(
    locale: FavoriteLocaleDataSourceProtocol,
    transformer: FavoriteGameTransformer = FavoriteGameTransformer()
  ) {
    self.locale = locale
    self.transformer = transformer
  }

  public func execute(request: Any?) -> AnyPublisher<[GameModel], Error> {
    getFavoriteGames()
  }

  public func getFavoriteGames() -> AnyPublisher<[GameModel], Error> {
    locale.getFavoriteGames()
      .map { [transformer] entities in
        entities.map { transformer.transformEntityToDomain(entity: $0) }
      }
      .eraseToAnyPublisher()
  }

  public func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    let entity = transformer.transformDomainToEntity(domain: game)
    return locale.addGameToFavorite(entity)
  }

  public func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    locale.deleteGameFromFavorite(gameId: id)
  }

  public func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    locale.isGameFavorite(gameId: id)
  }

}
