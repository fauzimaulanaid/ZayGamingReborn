//
//  FavoriteGameTransformer.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import Core
import CommonUI

public struct FavoriteGameTransformer: Mapper {

  public typealias Response = Any
  public typealias Entity = FavoriteGameEntity
  public typealias Domain = GameModel

  public init() {}

  public func transformEntityToDomain(entity: FavoriteGameEntity) -> GameModel {
    GameModel(
      id: entity.id,
      posterUrl: entity.posterUrl,
      gameTitle: entity.gameTitle,
      releaseDate: entity.releaseDate,
      rating: entity.rating
    )
  }

  public func transformDomainToEntity(domain: GameModel) -> FavoriteGameEntity {
    FavoriteGameEntity(
      id: domain.id,
      gameTitle: domain.gameTitle,
      posterUrl: domain.posterUrl,
      releaseDate: domain.releaseDate,
      rating: domain.rating
    )
  }

}
