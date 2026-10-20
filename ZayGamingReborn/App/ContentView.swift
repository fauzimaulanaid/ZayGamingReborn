//
//  ContentView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI
import UIKit

struct ContentView: View {

  @State private var homeViewModel = HomeViewModel()

  var body: some View {
    TabView {
      Tab {
        NavigationStack {
          HomeView(viewModel: homeViewModel)
        }
      } label: {
        Label {
          Text("Games")
        } icon: {
          Image(uiImage: .outlinedSymbol("gamecontroller"))
        }
      }
      Tab {
        AboutView()
      } label: {
        Label {
          Text("About")
        } icon: {
          Image(uiImage: .outlinedSymbol("person"))
        }
      }
    }
  }

}

private extension UIImage {

  /// Tab bars swap SF Symbols for their `.fill` variant. Flattening the symbol into a
  /// template bitmap keeps it outlined in every state.
  static func outlinedSymbol(_ name: String) -> UIImage {
    let configuration = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
    guard let symbol = UIImage(systemName: name, withConfiguration: configuration) else {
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
