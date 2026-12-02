//
//  GamesTransformer.swift
//  Home
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Core
import CommonUI

public struct GamesTransformer: Mapper {

  public typealias Response = [GameResponse]
  public typealias Entity = Any
  public typealias Domain = [GameModel]

  public init() {}

  public func transformResponseToDomain(response: [GameResponse]) -> [GameModel] {
    response.compactMap { result in
      guard let id = result.id else { return nil }

      return GameModel(
        id: id,
        posterUrl: result.backgroundImage ?? "",
        gameTitle: result.name ?? "",
        releaseDate: result.released.flatMap(Self.parseReleaseDate),
        rating: result.rating.flatMap { $0 > 0 ? $0 : nil }
      )
    }
  }

  private static func parseReleaseDate(_ text: String) -> Date? {
    try? Date(text, strategy: Date.ISO8601FormatStyle().year().month().day())
  }

}
