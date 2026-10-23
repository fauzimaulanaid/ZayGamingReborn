//
//  APICall.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation

enum API {

  static let baseURL = URL(string: "https://api.rawg.io/api")!

}

protocol Endpoint {

  var path: String { get }
  var queryItems: [URLQueryItem] { get }

}

extension Endpoint {

  var queryItems: [URLQueryItem] { [] }

  var url: URL? {
    var components = URLComponents(
      url: API.baseURL.appending(path: path),
      resolvingAgainstBaseURL: false
    )
    components?.queryItems = queryItems + [URLQueryItem(name: "key", value: APIConfig.key)]
    return components?.url
  }

}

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
