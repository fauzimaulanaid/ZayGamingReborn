//
//  HomeRepository.swift
//  Home
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Combine
import Core
import CommonUI

public struct HomeRepository<Remote: DataSource, Transformer: Mapper>: Repository
where
  Remote.Request == Any,
  Remote.Response == [GameResponse],
  Transformer.Response == [GameResponse],
  Transformer.Domain == [GameModel] {

  public typealias Request = Any
  public typealias Response = [GameModel]

  private let remoteDataSource: Remote
  private let mapper: Transformer

  public init(remoteDataSource: Remote, mapper: Transformer) {
    self.remoteDataSource = remoteDataSource
    self.mapper = mapper
  }

  public func execute(request: Any?) -> AnyPublisher<[GameModel], Error> {
    remoteDataSource.execute(request: request)
      .map { mapper.transformResponseToDomain(response: $0) }
      .eraseToAnyPublisher()
  }

}
