//
//  GameDetailModel.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 25/10/26.
//

import Foundation

nonisolated struct GameDetailModel: Equatable, Identifiable {
  
  let id: Int
  let description: String
  let website: String
  let publishers: String
  let genres: String
  
}
