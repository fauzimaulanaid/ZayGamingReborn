//
//  GameDetailTransformer.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 25/10/26.
//

import Foundation
import Core

public struct GameDetailTransformer: Mapper {

  public typealias Response = GameDetailResponse
  public typealias Entity = Any
  public typealias Domain = GameDetailModel

  public init() {}

  public func transformResponseToEntity(response: GameDetailResponse) -> Any {
    fatalError("Entity mapping not supported")
  }

  public func transformEntityToDomain(entity: Any) -> GameDetailModel {
    fatalError("Entity mapping not supported")
  }

  public func transformResponseToDomain(response: GameDetailResponse) -> GameDetailModel {
    GameDetailModel(
      id: response.id,
      description: response.description ?? "-",
      website: response.website ?? "-",
      publishers: Self.joinedNames(response.publishers),
      genres: Self.joinedNames(response.genres)
    )
  }

  public func transformDomainToEntity(domain: GameDetailModel) -> Any {
    fatalError("Entity mapping not supported")
  }

  private static func joinedNames(_ items: [NamedResponse]?) -> String {
    let names = (items ?? [])
      .compactMap(\.name)
      .filter { !$0.isEmpty }
    return names.isEmpty ? "-" : names.joined(separator: ", ")
  }

}
