//
//  File.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import Combine

public protocol UseCase {
  associatedtype Request
  associatedtype Response
  
  func execute(request: Request?) -> AnyPublisher<Response, Error>
}
