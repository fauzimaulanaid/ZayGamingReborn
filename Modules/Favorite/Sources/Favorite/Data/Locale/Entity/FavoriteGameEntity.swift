//
//  FavoriteGameEntity.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation
import RealmSwift

public nonisolated class FavoriteGameEntity: Object {

  @Persisted(primaryKey: true) public var id: Int = 0
  @Persisted public var gameTitle: String = ""
  @Persisted public var posterUrl: String = ""
  @Persisted public var releaseDate: Date?
  @Persisted public var rating: Double?

  public convenience init(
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
