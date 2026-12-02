//
//  HomeRemoteDataSource.swift
//  Home
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Alamofire
import Combine
import Core

public struct HomeRemoteDataSource: DataSource {

  public typealias Request = Any
  public typealias Response = [GameResponse]

  private let session: Session
  private let endpointURL: URL?

  public init(session: Session = .default, endpointURL: URL? = nil) {
    self.session = session
    self.endpointURL = endpointURL
  }

  public func execute(request: Any?) -> AnyPublisher<[GameResponse], Error> {
    Future<[GameResponse], Error> { completion in
      guard let url = self.endpointURL ?? Endpoints.Gets.games.url else {
        completion(.failure(APIError.invalidURL))
        return
      }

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
    }
    .eraseToAnyPublisher()
  }

}

public enum Endpoints {

  public enum Gets: Endpoint {
    case games

    public var path: String {
      switch self {
      case .games: "games"
      }
    }
  }

}
