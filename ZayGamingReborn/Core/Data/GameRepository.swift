//
//  GameRepository.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Combine


protocol GameRepositoryProtocol {
  
  func getGames() -> AnyPublisher<[GameModel], Error>
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error>

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error>

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error>

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

final class GameRepository: NSObject {
  
  typealias GameInstance = (RemoteDataSource, LocaleDataSource) -> GameRepository
  
  fileprivate let remote: RemoteDataSource
  fileprivate let locale: LocaleDataSource
  
  init(remote: RemoteDataSource, locale: LocaleDataSource) {
    self.remote = remote
    self.locale = locale
  }
  
  static let sharedInstance: GameInstance = { remoteRepo, localeRepo in
    return GameRepository(remote: remoteRepo, locale: localeRepo)
  }
  
}

extension GameRepository: GameRepositoryProtocol {
  
  func getGames() -> AnyPublisher<[GameModel], any Error> {
    return self.remote.getGames()
      .map { GameMapper.mapGamesResponseToDomain(input: $0) }
      .eraseToAnyPublisher()
  }
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, any Error> {
    return self.remote.getGameDetail(gameId: id)
      .map { GameMapper.mapGameDetailResponseToDomain(input: $0) }
      .eraseToAnyPublisher()
  }

  func getFavoriteGames() -> AnyPublisher<[GameModel], any Error> {
    return self.locale.getFavoriteGames()
      .map { GameMapper.mapFavoriteGamesEntitiesToDomain(input: $0) }
      .eraseToAnyPublisher()
  }

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, any Error> {
    return self.locale.addGameToFavorite(GameMapper.mapGameDomainToEntity(input: game))
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return self.locale.deleteGameFromFavorite(gameId: id)
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return self.locale.isGameFavorite(gameId: id)
  }

}
