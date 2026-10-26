//
//  GameMapper.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation

nonisolated final class GameMapper {
  
  static func mapGamesResponseToDomain(
    input gameResponses: [GameResponse]
  ) -> [GameModel] {
    return gameResponses.compactMap { result in
      guard let id = result.id else {
        return nil
      }
      
      return GameModel(
        id: id,
        posterUrl: result.backgroundImage ?? "",
        gameTitle: result.name ?? "",
        releaseDate: result.released.flatMap(Self.parseReleaseDate),
        rating: result.rating.flatMap { $0 > 0 ? $0 : nil }
      )
    }
  }
  
  static func mapGameDetailResponseToDomain(
    input gameDetailResponse: GameDetailResponse
  ) -> GameDetailModel {
    return GameDetailModel(
      id: gameDetailResponse.id,
      description: gameDetailResponse.description ?? "-",
      website: gameDetailResponse.website ?? "-",
      publishers: joinedNames(gameDetailResponse.publishers),
      genres: joinedNames(gameDetailResponse.genres)
    )
  }

  private static func joinedNames(_ items: [NamedResponse]?) -> String {
    let names = (items ?? [])
      .compactMap(\.name)
      .filter { !$0.isEmpty }
    return names.isEmpty ? "-" : names.joined(separator: ", ")
  }

  private static func parseReleaseDate(_ text: String) -> Date? {
    try? Date(text, strategy: Date.ISO8601FormatStyle().year().month().day())
  }

}
