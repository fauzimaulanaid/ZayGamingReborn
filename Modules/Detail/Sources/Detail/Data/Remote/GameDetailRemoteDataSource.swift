//
//  GameDetailRemoteDataSource.swift
//  Detail
//
//  Created by Muhammad Fauzi Maulana on 23/10/26.
//

import Foundation
import Alamofire
import Combine
import Core

public struct GameDetailRemoteDataSource: DataSource {

  public typealias Request = Int
  public typealias Response = GameDetailResponse

  private let session: Session

  public init(session: Session = .default) {
    self.session = session
  }

  public func execute(request: Int?) -> AnyPublisher<GameDetailResponse, Error> {
    Future<GameDetailResponse, Error> { completion in
      guard let id = request else {
        completion(.failure(APIError.invalidURL))
        return
      }

      guard let url = DetailEndpoints.Gets.gameDetail(id: id).url else {
        completion(.failure(APIError.invalidURL))
        return
      }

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
    }
    .eraseToAnyPublisher()
  }

}

public enum DetailEndpoints {

  public enum Gets: Endpoint {
    case gameDetail(id: Int)

    public var path: String {
      switch self {
      case .gameDetail(let id): "games/\(id)"
      }
    }
  }

}
