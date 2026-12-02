//
//  GameDetailResponse.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 25/10/26.
//

import Foundation

public nonisolated struct GameDetailResponse: Decodable, Sendable {

  public let id: Int
  public let description: String?
  public let website: String?
  public let publishers: [NamedResponse]?
  public let genres: [NamedResponse]?

  public init(
    id: Int,
    description: String? = nil,
    website: String? = nil,
    publishers: [NamedResponse]? = nil,
    genres: [NamedResponse]? = nil
  ) {
    self.id = id
    self.description = description
    self.website = website
    self.publishers = publishers
    self.genres = genres
  }

  enum CodingKeys: String, CodingKey {
    case id
    case description = "description_raw"
    case website
    case publishers
    case genres
  }

}

public nonisolated struct NamedResponse: Decodable, Sendable {

  public let name: String?

  public init(name: String?) {
    self.name = name
  }

}
