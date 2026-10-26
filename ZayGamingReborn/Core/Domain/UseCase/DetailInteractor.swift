//
//  DetailInteractor.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 26/10/26.
//

import Foundation
import Combine

protocol DetailUseCase {
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error>
  
}

final class DetailInteractor: DetailUseCase {
  
  private let repository: GameRepositoryProtocol
  
  init(repository: GameRepositoryProtocol) {
    self.repository = repository
  }
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, any Error> {
    return repository.getGameDetail(gameId: id)
  }
  
}
