//
//  Endpoint.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import Foundation

public enum API {

  public static let baseURL = URL(string: "https://api.rawg.io/api")!

}

public protocol Endpoint {

  var path: String { get }
  var queryItems: [URLQueryItem] { get }

}

public extension Endpoint {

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
