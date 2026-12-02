//
//  GameModel.swift
//  CommonUI
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import Foundation

public struct GameModel: Hashable, Identifiable, Sendable {

  public let id: Int
  public let posterUrl: String
  public let gameTitle: String
  public let releaseDate: Date?
  public let rating: Double?

  public init(
    id: Int,
    posterUrl: String,
    gameTitle: String,
    releaseDate: Date? = nil,
    rating: Double? = nil
  ) {
    self.id = id
    self.posterUrl = posterUrl
    self.gameTitle = gameTitle
    self.releaseDate = releaseDate
    self.rating = rating
  }

}
