//
//  HomeView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI

struct HomeView: View {

  @Environment(\.openURL) private var openURL

  let viewModel: HomeViewModel

  private static let githubURL = URL(string: "https://github.com/fauzimaulanaid")!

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
    .toolbar {
      ToolbarItemGroup(placement: .topBarTrailing) {
        Button("Open Github", systemImage: "globe", action: openGithub)
        // TODO: enable once FavoriteView exists
        Button("Navigate to Favorite", systemImage: "heart.fill", action: navigateToFavorite)
          .disabled(true)
      }
    }
  }

  private func openGithub() {
    openURL(Self.githubURL)
  }

  private func navigateToFavorite() {
    // TODO: push FavoriteView
  }

}

#Preview {
  NavigationStack {
    HomeView(viewModel: HomeViewModel())
  }
}
