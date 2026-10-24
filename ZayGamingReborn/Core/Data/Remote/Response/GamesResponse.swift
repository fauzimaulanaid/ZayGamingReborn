//
//  GamesResponse.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 22/10/26.
//

import Foundation

nonisolated struct GamesResponse: Decodable {
  
  let games: [GameResponse]
  
  enum CodingKeys: String, CodingKey {
    case games = "results"
  }
  
}

nonisolated struct GameResponse: Decodable {
  
  let id: Int?
  let name: String?
  let released: String?
  let backgroundImage: String?
  let rating: Double?
  
  enum CodingKeys: String, CodingKey {
    case id
    case name
    case released
    case backgroundImage = "background_image"
    case rating
  }
  
}
