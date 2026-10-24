//
//  View+TabBar.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import SwiftUI

extension View {

  func hidesTabBar() -> some View {
    toolbarVisibility(.hidden, for: .tabBar)
  }

}
