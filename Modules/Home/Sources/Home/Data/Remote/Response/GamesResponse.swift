//
//  GamesResponse.swift
//  Home
//
//  Created by Muhammad Fauzi Maulana on 22/10/26.
//

import Foundation

public nonisolated struct GamesResponse: Decodable, Sendable {

  public let games: [GameResponse]

  enum CodingKeys: String, CodingKey {
    case games = "results"
  }

}

public nonisolated struct GameResponse: Decodable, Sendable {

  public let id: Int?
  public let name: String?
  public let released: String?
  public let backgroundImage: String?
  public let rating: Double?

  public init(
    id: Int?,
    name: String?,
    released: String?,
    backgroundImage: String?,
    rating: Double?
  ) {
    self.id = id
    self.name = name
    self.released = released
    self.backgroundImage = backgroundImage
    self.rating = rating
  }

  enum CodingKeys: String, CodingKey {
    case id
    case name
    case released
    case backgroundImage = "background_image"
    case rating
  }

}
