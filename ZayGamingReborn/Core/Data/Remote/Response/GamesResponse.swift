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
  let released: Date?
  let backgroundImage: URL?
  let rating: Double?
  
  enum CodingKeys: String, CodingKey {
    case id
    case name
    case released
    case backgroundImage = "background_image"
    case rating
  }
  
  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.id = try container.decodeIfPresent(Int.self, forKey: .id)
    self.name = try container.decodeIfPresent(String.self, forKey: .name)
    
    if let dateString = try container.decodeIfPresent(String.self, forKey: .released) {
      self.released = try? Date(dateString, strategy: Date.ISO8601FormatStyle().year().month().day())
    } else {
      self.released = nil
    }
    
    if let path =  try container.decodeIfPresent(String.self, forKey: .backgroundImage) {
      self.backgroundImage = URL(string: path)
    } else {
      self.backgroundImage = nil
    }
    
    self.rating = try container.decodeIfPresent(Double.self, forKey: .rating)
  }
  
}
