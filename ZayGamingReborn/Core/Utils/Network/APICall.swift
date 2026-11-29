//
//  APICall.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Core

enum Endpoints {

  enum Gets: Endpoint {
    case games
    case gameDetail(id: Int)

    var path: String {
      switch self {
      case .games: "games"
      case .gameDetail(let id): "games/\(id)"
      }
    }
  }

}
