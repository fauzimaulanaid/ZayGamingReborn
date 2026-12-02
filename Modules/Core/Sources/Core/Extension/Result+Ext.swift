//
//  Result+Ext.swift
//  Core
//
//  Created by Muhammad Fauzi Maulana on 29/11/26.
//

import RealmSwift

extension Results {

  public func toArray<T>(ofType: T.Type) -> [T] {
    compactMap { $0 as? T }
  }

}
