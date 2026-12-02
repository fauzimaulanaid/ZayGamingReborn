//
//  FavoriteGameView.swift
//  Favorite
//
//  Created by Muhammad Fauzi Maulana on 27/10/26.
//

import SwiftUI
import Combine
import Core
import CommonUI

public struct FavoriteGameView<DetailContent: View>: View {

  @State private var viewModel: FavoriteGameViewModel
  private let makeDetailView: (GameModel) -> DetailContent

  public init(
    viewModel: FavoriteGameViewModel,
    @ViewBuilder makeDetailView: @escaping (GameModel) -> DetailContent
  ) {
    _viewModel = State(initialValue: viewModel)
    self.makeDetailView = makeDetailView
  }

  public var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color(.systemGroupedBackground))
      .navigationTitle("Your Favorite Games")
      .navigationBarTitleDisplayMode(.inline)
      .onAppear { viewModel.send(.onAppear) }
      .hidesTabBar()
  }

  @ViewBuilder
  private var content: some View {
    let state = viewModel.state
    switch (state.phase, state.games.isEmpty) {
    case (.idle, _), (.loading, true):
      ProgressView()
    case (.failed(let message), true):
      ContentUnavailableView {
        Label("Unable to Load Favorites", systemImage: "exclamationmark.triangle")
      } description: {
        Text(verbatim: message)
      } actions: {
        Button("Try Again") { viewModel.send(.retryTapped) }
          .buttonStyle(.borderedProminent)
      }
    case (.loaded, true):
      ContentUnavailableView(
        "No Favorite Games",
        systemImage: "heart",
        description: Text("Games you add to favorites will appear here.")
      )
    default:
      gameList(state.games)
    }
  }

  private func gameList(_ games: [GameModel]) -> some View {
    List {
      ForEach(games) { game in
        NavigationLink {
          makeDetailView(game)
        } label: {
          GameRow(game: game)
        }
        .buttonStyle(.plain)
        .navigationLinkIndicatorVisibility(.hidden)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
          Button(role: .destructive) {
            viewModel.send(.deleteSwiped(gameId: game.id))
          } label: {
            Label("Remove from Favorites", systemImage: "trash")
          }
        }
      }
    }
    .listStyle(.plain)
    .scrollContentBackground(.hidden)
  }

}
