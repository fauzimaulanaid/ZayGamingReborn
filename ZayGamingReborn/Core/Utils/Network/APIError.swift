//
//  APIError.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation

enum APIError: LocalizedError {

  case invalidURL
  case requestFailed(statusCode: Int?, underlying: Error)

  var errorDescription: String? {
    switch self {
    case .invalidURL: "The request URL is invalid."
    case .requestFailed(let statusCode, let underlying):
      if let statusCode {
        "The request failed with status \(statusCode): \(underlying.localizedDescription)"
      } else {
        "The request failed: \(underlying.localizedDescription)"
      }
    }
  }

}
