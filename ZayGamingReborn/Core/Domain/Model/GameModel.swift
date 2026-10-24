//
//  GameModel.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import Foundation

nonisolated struct GameModel: Hashable, Identifiable {
  
  let id: Int
  let posterUrl: String
  let gameTitle: String
  let releaseDate: Date?
  let rating: Double?
  
}
