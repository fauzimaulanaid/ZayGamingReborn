//
//  FavoriteGameEntity.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import Realm
import RealmSwift

nonisolated class FavoriteGameEntity: Object {
  
  @Persisted(primaryKey: true) var id: Int = 0
  @Persisted var gameTitle: String = ""
  @Persisted var posterUrl: String = ""
  @Persisted var releaseDate: Date?
  @Persisted var rating: Double?

  convenience init(
    id: Int,
    gameTitle: String,
    posterUrl: String,
    releaseDate: Date?,
    rating: Double?
  ) {
    self.init()
    self.id = id
    self.gameTitle = gameTitle
    self.posterUrl = posterUrl
    self.releaseDate = releaseDate
    self.rating = rating
  }

}
