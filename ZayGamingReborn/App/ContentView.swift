//
//  ContentView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI
import UIKit

struct ContentView: View {

  @State private var homeViewModel: HomeViewModel
  private let detailUseCase: DetailUseCase
  private let favoriteUseCase: FavoriteUseCase

  init() {
    let injection = Injection()
    _homeViewModel = State(initialValue: HomeViewModel(homeUseCase: injection.provideHome()))
    detailUseCase = injection.provideDetail()
    favoriteUseCase = injection.provideFavorite()
  }

  var body: some View {
    TabView {
      Tab {
        NavigationStack {
          HomeView(
            viewModel: homeViewModel,
            makeDetailViewModel: { game in
              GameDetailViewModel(game: game, detailUseCase: detailUseCase)
            },
            makeFavoriteViewModel: {
              FavoriteGameViewModel(favoriteUseCase: favoriteUseCase)
            }
          )
        }
      } label: {
        tabLabel("Games", icon: TabIcon.games)
      }
      Tab {
        AboutView()
      } label: {
        tabLabel("About", icon: TabIcon.about)
      }
    }
  }

  private func tabLabel(_ title: LocalizedStringKey, icon: UIImage) -> some View {
    Label {
      Text(title)
    } icon: {
      Image(uiImage: icon)
    }
  }

}

private enum TabIcon {

  static let games = UIImage.outlinedSymbol("gamecontroller")
  static let about = UIImage.outlinedSymbol("person")

}

private extension UIImage {

  static func outlinedSymbol(_ name: String) -> UIImage {
    let configuration = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
    guard let symbol = UIImage(systemName: name, withConfiguration: configuration) else {
      assertionFailure("Unknown SF Symbol name: \(name)")
      return UIImage()
    }
    let flattened = UIGraphicsImageRenderer(size: symbol.size).image { _ in
      symbol.withTintColor(.black, renderingMode: .alwaysOriginal).draw(at: .zero)
    }
    return flattened.withRenderingMode(.alwaysTemplate)
  }

}

#Preview {
  ContentView()
}
