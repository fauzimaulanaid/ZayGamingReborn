//
//  PosterImage.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import SwiftUI
import CachedAsyncImage

struct PosterImage: View {

  let url: URL?
  var cornerRadius: CGFloat = 14

  var body: some View {
    Color(.tertiarySystemFill)
      .overlay { content }
      .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
  }

  @ViewBuilder
  private var content: some View {
    if let url {
      CachedAsyncImage(url: url) { phase in
        switch phase {
        case .success(let image):
          image
            .resizable()
            .scaledToFill()
        case .failure:
          placeholder
        default:
          ProgressView()
        }
      }
    } else {
      placeholder
    }
  }

  private var placeholder: some View {
    Image(systemName: "photo")
      .font(.title)
      .foregroundStyle(.secondary)
      .accessibilityHidden(true)
  }

}

#Preview("Poster") {
  PosterImage(url: URL(string: "https://media.rawg.io/media/resize/640/-/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg"))
    .frame(height: 175)
    .padding()
}

#Preview("No URL") {
  PosterImage(url: nil)
    .frame(height: 175)
    .padding()
}
