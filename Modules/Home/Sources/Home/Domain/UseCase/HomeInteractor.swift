//
//  HomeInteractor.swift
//  Home
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import Foundation
import Combine
import Core
import CommonUI

public protocol HomeUseCase: AnyObject {

  func getGames() -> AnyPublisher<[GameModel], Error>

}

public final class HomeInteractor<R: Repository>: HomeUseCase where R.Request == Any, R.Response == [GameModel] {

  private let repository: R

  public init(repository: R) {
    self.repository = repository
  }

  public func getGames() -> AnyPublisher<[GameModel], Error> {
    repository.execute(request: nil)
  }

}
