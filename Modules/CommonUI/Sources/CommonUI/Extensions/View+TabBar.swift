//
//  View+TabBar.swift
//  CommonUI
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import SwiftUI

#if os(iOS)
public extension View {

  func hidesTabBar() -> some View {
    toolbarVisibility(.hidden, for: .tabBar)
  }

}
#endif
