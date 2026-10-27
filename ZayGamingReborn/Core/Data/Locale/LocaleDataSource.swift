//
//  LocaleDataSource.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import RealmSwift
import Combine

protocol LocaleDataSourceProtocol: AnyObject {
  
  func getFavoriteGames() -> AnyPublisher<[FavoriteGameEntity], Error>
  
  func addGameToFavorite(_ favoriteGame: FavoriteGameEntity) -> AnyPublisher<Bool, Error>

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error>

}

final class LocaleDataSource: NSObject  {
  private let realm: Realm?
  
  init(realm: Realm?) {
    self.realm = realm
  }
  
  static let sharedInstance: (Realm?) -> LocaleDataSource = { realmDatabase in
    return LocaleDataSource(realm: realmDatabase)
  }
}

extension LocaleDataSource: LocaleDataSourceProtocol {
  
  func getFavoriteGames() -> AnyPublisher<[FavoriteGameEntity], any Error> {
    return Future<[FavoriteGameEntity], Error> { completion in
      if let realm = self.realm {
        let favoriteGames: Results<FavoriteGameEntity> = {
          realm.objects(FavoriteGameEntity.self)
        }()
        
        completion(.success(favoriteGames.toArray(ofType: FavoriteGameEntity.self)))
      } else {
        completion(.failure(DatabaseError.invalidInstance))
      }
    }.eraseToAnyPublisher()
  }
  
  func addGameToFavorite(_ favoriteGame: FavoriteGameEntity) -> AnyPublisher<Bool, any Error> {
    return Future<Bool, Error> { completion in
      if let realm = self.realm {
        do {
          try realm.write {
            realm.add(favoriteGame, update: .all)
            completion(.success(true))
          }
        } catch {
          completion(.failure(DatabaseError.requestFailed))
        }
      } else {
        completion(.failure(DatabaseError.invalidInstance))
      }
    }.eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return Future<Bool, Error> { completion in
      if let realm = self.realm {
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
      } else {
        completion(.failure(DatabaseError.invalidInstance))
      }
    }.eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, any Error> {
    return Future<Bool, Error> { completion in
      if let realm = self.realm {
        let favoriteGame = realm.object(ofType: FavoriteGameEntity.self, forPrimaryKey: id)
        completion(.success(favoriteGame != nil))
      } else {
        completion(.failure(DatabaseError.invalidInstance))
      }
    }.eraseToAnyPublisher()
  }

}

extension Results {
  func toArray<T>(ofType: T.Type) -> [T] {
    return compactMap { $0 as? T }
  }
}
