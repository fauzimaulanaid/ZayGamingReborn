//
//  RemoteDataSource.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Alamofire
import Combine
import Core

protocol RemoteDataSourceProtocol: AnyObject {
  
  func getGames() -> AnyPublisher<[GameResponse], Error>
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailResponse, Error>
  
}

final class RemoteDataSource: NSObject {
  
  private let session: Session
  
  init(session: Session = .default) {
    self.session = session
    super.init()
  }
  
  static let sharedInstance: RemoteDataSource = RemoteDataSource()
  
}

extension RemoteDataSource: RemoteDataSourceProtocol {
  
  func getGames() -> AnyPublisher<[GameResponse], any Error> {
    return Future<[GameResponse], Error> { completion in
      if let url = Endpoints.Gets.games.url {
        self.session.request(url)
          .validate()
          .responseDecodable(of: GamesResponse.self) { response in
            switch response.result {
            case .success(let value):
              completion(.success(value.games))
            case .failure(let error):
              completion(.failure(APIError.requestFailed(
                statusCode: response.response?.statusCode,
                underlying: error
              )))
            }
          }
      } else {
        completion(.failure(APIError.invalidURL))
      }
    }.eraseToAnyPublisher()
  }
  
  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailResponse, any Error> {
    return Future<GameDetailResponse, Error> { completion in
      if let url = Endpoints.Gets.gameDetail(id: id).url {
        self.session.request(url)
          .validate()
          .responseDecodable(of: GameDetailResponse.self) { response in
            switch response.result {
            case .success(let value):
              completion(.success(value))
            case .failure(let error):
              completion(.failure(APIError.requestFailed(
                statusCode: response.response?.statusCode,
                underlying: error
              )))
            }
          }
      } else {
        completion(.failure(APIError.invalidURL))
      }
    }.eraseToAnyPublisher()
  }
  
}
