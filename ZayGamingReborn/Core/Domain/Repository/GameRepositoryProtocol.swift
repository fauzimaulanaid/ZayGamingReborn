//
//  GameRepositoryProtocol.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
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
