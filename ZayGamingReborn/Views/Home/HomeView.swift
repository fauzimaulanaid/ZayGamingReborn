//
//  HomeView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI

struct HomeView: View {

  let viewModel: HomeViewModel

  var body: some View {
    ScrollView {
      LazyVStack(spacing: 16) {
        ForEach(viewModel.state.games) { game in
          GameRow(game: game)
        }
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 8)
    }
    .background(Color(.systemGroupedBackground))
    .navigationTitle("Zay Gaming")
    .navigationBarTitleDisplayMode(.inline)
  }

}

#Preview {
  NavigationStack {
    HomeView(viewModel: HomeViewModel())
  }
}
