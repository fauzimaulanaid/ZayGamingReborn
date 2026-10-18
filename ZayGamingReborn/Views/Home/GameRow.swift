//
//  GameRow.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI
import CachedAsyncImage

struct GameRow: View {

  private enum Metrics {
    static let cornerRadius: CGFloat = 14
    static let contentPadding: CGFloat = 16
    static let posterSize = CGSize(width: 220, height: 128)
    static let sectionSpacing: CGFloat = 8
    static let textSpacing: CGFloat = 4
    static let starLeading: CGFloat = 8
    static let ratingLeading: CGFloat = 4
  }

  let game: GameModel

  var body: some View {
    VStack(alignment: .leading, spacing: Metrics.sectionSpacing) {
      HStack(spacing: 0) {
        poster

        Image(systemName: "star.fill")
          .foregroundStyle(.yellow)
          .padding(.leading, Metrics.starLeading)

        Text(game.ratingText)
          .font(.system(size: 14))
          .padding(.leading, Metrics.ratingLeading)
      }

      info
    }
    .padding(Metrics.contentPadding)
    .frame(maxWidth: .infinity, alignment: .leading)
    .cardBackground(cornerRadius: Metrics.cornerRadius)
  }

}

private extension GameRow {

  var poster: some View {
    CachedAsyncImage(url: URL(string: game.posterUrl)) { image in
      image.resizable()
    } placeholder: {
      ProgressView()
    }
    .clipShape(RoundedRectangle(cornerRadius: Metrics.cornerRadius))
    .scaledToFit()
    .frame(width: Metrics.posterSize.width, height: Metrics.posterSize.height)
  }

  var info: some View {
    VStack(alignment: .leading, spacing: Metrics.textSpacing) {
      Text(game.gameTitle)
        .font(.system(size: 22, weight: .bold))

      Text(game.releaseDate)
        .font(.system(size: 17))
    }
  }

}

extension View {

  func cardBackground(cornerRadius: CGFloat) -> some View {
    background(
      RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        .fill(Color(.secondarySystemGroupedBackground))
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    )
  }

}

#Preview {
  GameRow(
    game: GameModel(
      id: 1,
      posterUrl: "https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg",
      gameTitle: "Grand Theft Auto",
      releaseDate: "Released on 12/09/2025",
      ratingText: "4.9/5.0"
    )
  )
}
