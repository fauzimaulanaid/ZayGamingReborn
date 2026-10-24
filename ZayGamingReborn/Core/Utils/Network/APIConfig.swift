//
//  APIConfig.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation

enum APIConfig {

  static let key: String = {
    guard let key = Bundle.main.object(forInfoDictionaryKey: "RAWGAPIKey") as? String, !key.isEmpty else {
      assertionFailure("Missing RAWG API key.")
      return ""
    }
    return key
  }()

}
