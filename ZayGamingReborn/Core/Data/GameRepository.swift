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
  
}

final class GameRepository: NSObject {
  
  typealias GameInstance = (RemoteDataSource) -> GameRepository
  
  fileprivate let remote: RemoteDataSource
  
  init(remote: RemoteDataSource) {
    self.remote = remote
  }
  
  static let sharedInstance: GameInstance = { remoteRepo in
    return GameRepository(remote: remoteRepo)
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
  
}
