//
//  HomeInteractor.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import Foundation
import Combine

protocol HomeUseCase {
  
  func getGames() -> AnyPublisher<[GameModel], Error>
  
}

final class HomeInteractor: HomeUseCase {
  
  private let repository: GameRepositoryProtocol
  
  init(repository: GameRepositoryProtocol) {
    self.repository = repository
  }
  
  func getGames() -> AnyPublisher<[GameModel], any Error> {
    return repository.getGames()
  }
  
}
