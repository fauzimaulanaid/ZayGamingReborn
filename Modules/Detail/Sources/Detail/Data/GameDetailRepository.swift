//
//  GameDetailRepository.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Combine
import Core
import CommonUI
import Favorite

public protocol GameDetailRepositoryProtocol: AnyObject {

  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error>
  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error>
  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>
  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

public final class GameDetailRepository: GameDetailRepositoryProtocol {

  private let remoteDataSource: GameDetailRemoteDataSource
  private let mapper: GameDetailTransformer
  private let favoriteRepository: FavoriteRepositoryProtocol

  public init(
    remoteDataSource: GameDetailRemoteDataSource = GameDetailRemoteDataSource(),
    mapper: GameDetailTransformer = GameDetailTransformer(),
    favoriteRepository: FavoriteRepositoryProtocol
  ) {
    self.remoteDataSource = remoteDataSource
    self.mapper = mapper
    self.favoriteRepository = favoriteRepository
  }

  public func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error> {
    remoteDataSource.execute(request: id)
      .map { [mapper] in mapper.transformResponseToDomain(response: $0) }
      .eraseToAnyPublisher()
  }

  public func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    favoriteRepository.addGameToFavorite(game)
  }

  public func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    favoriteRepository.deleteGameFromFavorite(gameId: id)
  }

  public func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    favoriteRepository.isGameFavorite(gameId: id)
  }

}
