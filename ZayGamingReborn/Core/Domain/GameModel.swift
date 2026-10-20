//
//  GameModel.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import Foundation

struct GameModel: Hashable, Identifiable {
  
  let id: Int
  let posterUrl: String
  let gameTitle: String
  let releaseDate: String
  let ratingText: String
  
}
