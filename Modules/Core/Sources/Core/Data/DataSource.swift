//
//  File.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 25/11/26.
//

import Combine

public protocol DataSource {
  associatedtype Request
  associatedtype Response
  
  func execute(request: Request?) -> AnyPublisher<Response, Error>
}
