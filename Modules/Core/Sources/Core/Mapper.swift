//
//  Mapper.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import Foundation

public protocol Mapper {
  associatedtype Response
  associatedtype Entity
  associatedtype Domain

  func transformResponseToEntity(response: Response) -> Entity
  func transformEntityToDomain(entity: Entity) -> Domain
  func transformResponseToDomain(response: Response) -> Domain
  func transformDomainToEntity(domain: Domain) -> Entity
}

public extension Mapper {

  func transformResponseToEntity(response: Response) -> Entity {
    fatalError("transformResponseToEntity(response:) has not been implemented")
  }

  func transformEntityToDomain(entity: Entity) -> Domain {
    fatalError("transformEntityToDomain(entity:) has not been implemented")
  }

  func transformResponseToDomain(response: Response) -> Domain {
    fatalError("transformResponseToDomain(response:) has not been implemented")
  }

  func transformDomainToEntity(domain: Domain) -> Entity {
    fatalError("transformDomainToEntity(domain:) has not been implemented")
  }

}
