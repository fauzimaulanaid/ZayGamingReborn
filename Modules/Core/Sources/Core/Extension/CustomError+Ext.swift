//
//  CustomError+Ext.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import Foundation

public enum APIError: LocalizedError {

  case invalidURL
  case requestFailed(statusCode: Int?, underlying: Error)

  public var errorDescription: String? {
    switch self {
    case .invalidURL:
      return "The request URL is invalid."
    case .requestFailed(let statusCode, let underlying):
      if let statusCode {
        return "The request failed with status \(statusCode): \(underlying.localizedDescription)"
      } else {
        return "The request failed: \(underlying.localizedDescription)"
      }
    }
  }

}

public enum DatabaseError: LocalizedError {

  case invalidInstance
  case requestFailed

  public var errorDescription: String? {
    switch self {
    case .invalidInstance:
      return "Database can't instance."
    case .requestFailed:
      return "Your request failed."
    }
  }

}
