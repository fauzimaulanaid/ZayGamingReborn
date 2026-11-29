//
//  GameDetailModel.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 25/10/26.
//

import Foundation

public nonisolated struct GameDetailModel: Equatable, Identifiable, Sendable {

  public let id: Int
  public let description: String
  public let website: String
  public let publishers: String
  public let genres: String

  public init(
    id: Int,
    description: String,
    website: String,
    publishers: String,
    genres: String
  ) {
    self.id = id
    self.description = description
    self.website = website
    self.publishers = publishers
    self.genres = genres
  }

}
