//
//  GameRow.swift
//  CommonUI
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import SwiftUI

public struct GameRow: View {

  private enum Metrics {
    static let cornerRadius: CGFloat = 14
    static let contentPadding: CGFloat = 16
    static let posterSize = CGSize(width: 220, height: 128)
    static let sectionSpacing: CGFloat = 8
    static let textSpacing: CGFloat = 4
    static let starLeading: CGFloat = 8
    static let ratingLeading: CGFloat = 4
  }

  public let game: GameModel

  public init(game: GameModel) {
    self.game = game
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: Metrics.sectionSpacing) {
      HStack(spacing: 0) {
        PosterImage(url: game.posterURL, cornerRadius: Metrics.cornerRadius)
          .aspectRatio(Metrics.posterSize.width / Metrics.posterSize.height, contentMode: .fit)
          .frame(maxWidth: Metrics.posterSize.width)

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

public extension View {

  func cardBackground(cornerRadius: CGFloat) -> some View {
    background(
      RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        .fill(Color(.secondarySystemGroupedBackground))
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    )
  }

}
