//
//  ContentView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI

struct ContentView: View {

  @State private var homeViewModel = HomeViewModel()

  var body: some View {
    NavigationStack {
      HomeView(viewModel: homeViewModel)
    }
  }

}

#Preview {
  ContentView()
}
