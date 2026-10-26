//
//  GameDetailResponse.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 25/10/26.
//

import Foundation

nonisolated struct GameDetailResponse: Decodable {
  
  let id: Int
  let description: String?
  let website: String?
  let publishers: [NamedResponse]?
  let genres: [NamedResponse]?
  
  enum CodingKeys: String, CodingKey {
    case id
    case description = "description_raw"
    case website
    case publishers
    case genres
  }
  
}

nonisolated struct NamedResponse: Decodable {
  let name: String?
}
