//
//  FavoriteLocaleDataSource.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import RealmSwift
import Combine
import Core

public protocol FavoriteLocaleDataSourceProtocol: AnyObject {

  func getFavoriteGames() -> AnyPublisher<[FavoriteGameEntity], Error>
  func addGameToFavorite(_ favoriteGame: FavoriteGameEntity) -> AnyPublisher<Bool, Error>
  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>
  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

public final class FavoriteLocaleDataSource: NSObject, FavoriteLocaleDataSourceProtocol {

  private let realm: Realm?

  public init(realm: Realm?) {
    self.realm = realm
    super.init()
  }

  public func getFavoriteGames() -> AnyPublisher<[FavoriteGameEntity], Error> {
    Future<[FavoriteGameEntity], Error> { completion in
      guard let realm = self.realm else {
        completion(.failure(DatabaseError.invalidInstance))
        return
      }

      let favoriteGames = realm.objects(FavoriteGameEntity.self)
      completion(.success(favoriteGames.toArray(ofType: FavoriteGameEntity.self)))
    }
    .eraseToAnyPublisher()
  }

  public func addGameToFavorite(_ favoriteGame: FavoriteGameEntity) -> AnyPublisher<Bool, Error> {
    Future<Bool, Error> { completion in
      guard let realm = self.realm else {
        completion(.failure(DatabaseError.invalidInstance))
        return
      }

      do {
        try realm.write {
          realm.add(favoriteGame, update: .all)
          completion(.success(true))
        }
      } catch {
        completion(.failure(DatabaseError.requestFailed))
      }
    }
    .eraseToAnyPublisher()
  }

  public func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Future<Bool, Error> { completion in
      guard let realm = self.realm else {
        completion(.failure(DatabaseError.invalidInstance))
        return
      }

      guard let favoriteGame = realm.object(ofType: FavoriteGameEntity.self, forPrimaryKey: id) else {
        completion(.success(false))
        return
      }

      do {
        try realm.write {
          realm.delete(favoriteGame)
          completion(.success(true))
        }
      } catch {
        completion(.failure(DatabaseError.requestFailed))
      }
    }
    .eraseToAnyPublisher()
  }

  public func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Future<Bool, Error> { completion in
      guard let realm = self.realm else {
        completion(.failure(DatabaseError.invalidInstance))
        return
      }

      let favoriteGame = realm.object(ofType: FavoriteGameEntity.self, forPrimaryKey: id)
      completion(.success(favoriteGame != nil))
    }
    .eraseToAnyPublisher()
  }

}
