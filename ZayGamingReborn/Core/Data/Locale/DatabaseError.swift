//
//  DatabaseError.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import Foundation

enum DatabaseError: LocalizedError {
  case invalidInstance
  case requestFailed
  
  var errorDescription: String? {
    switch self {
    case .invalidInstance: return "Database can't instance."
    case .requestFailed: return "Your request failed."
    }
  }
}
