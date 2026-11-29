//
//  APIConfig.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import Foundation

public enum APIConfig {

  public static let key: String = {
    guard let key = Bundle.main.object(forInfoDictionaryKey: "RAWGAPIKey") as? String, !key.isEmpty else {
      assertionFailure("Missing RAWG API key.")
      return ""
    }
    return key
  }()

}
