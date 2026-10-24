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
          .layoutPriority(1)
          .accessibilityHidden(true)

        Text(game.ratingText)
          .font(.subheadline)
          .fixedSize(horizontal: true, vertical: false)
          .padding(.leading, Metrics.ratingLeading)
          .layoutPriority(1)
          .accessibilityLabel(game.ratingAccessibilityLabel)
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
    Color(.tertiarySystemFill)
      .aspectRatio(Metrics.posterSize.width / Metrics.posterSize.height, contentMode: .fit)
      .frame(maxWidth: Metrics.posterSize.width)
      .overlay {
        if let url = URL(string: game.posterUrl) {
          CachedAsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
              image
                .resizable()
                .scaledToFill()
            case .failure:
              posterPlaceholder
            default:
              ProgressView()
            }
          }
        } else {
          posterPlaceholder
        }
      }
      .clipShape(RoundedRectangle(cornerRadius: Metrics.cornerRadius))
  }

  var posterPlaceholder: some View {
    Image(systemName: "photo")
      .font(.title)
      .foregroundStyle(.secondary)
  }

  var info: some View {
    VStack(alignment: .leading, spacing: Metrics.textSpacing) {
      Text(game.gameTitle)
        .font(.title2.bold())
        .lineLimit(1)

      Text(game.releaseDateText)
        .font(.body)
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

#Preview("With Poster") {
  GameRow(
    game: GameModel(
      id: 1,
      posterUrl: "https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg",
      gameTitle: "Grand Theft Auto",
      releaseDate: Date(timeIntervalSince1970: 1_757_635_200),
      rating: 4.9
    )
  )
}

#Preview("No Poster") {
  GameRow(
    game: GameModel(
      id: 2,
      posterUrl: "",
      gameTitle: "Game Without Poster",
      releaseDate: nil,
      rating: nil
    )
  )
}
