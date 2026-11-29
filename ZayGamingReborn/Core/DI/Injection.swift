//
//  Injection.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import Foundation
import RealmSwift
import Core
import CommonUI
import Home
import Favorite
import Detail

final class Injection: NSObject {

  private let realm = try? Realm()

  func provideHomeViewModel() -> HomeViewModel {
    let remote = HomeRemoteDataSource()
    let transformer = GamesTransformer()
    let repository = HomeRepository(remoteDataSource: remote, mapper: transformer)
    let interactor = HomeInteractor(repository: repository)
    return HomeViewModel(homeUseCase: interactor)
  }

  func provideFavoriteViewModel() -> FavoriteGameViewModel {
    let locale = FavoriteLocaleDataSource(realm: realm)
    let repository = FavoriteRepository(locale: locale)
    let interactor = FavoriteInteractor(repository: repository)
    return FavoriteGameViewModel(favoriteUseCase: interactor)
  }

  func provideDetailViewModel(game: GameModel) -> GameDetailViewModel {
    let locale = FavoriteLocaleDataSource(realm: realm)
    let favoriteRepo = FavoriteRepository(locale: locale)
    let detailRepo = GameDetailRepository(favoriteRepository: favoriteRepo)
    let interactor = DetailInteractor(repository: detailRepo)
    return GameDetailViewModel(game: game, detailUseCase: interactor)
  }

}
