//
//  GameDetailView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import SwiftUI

struct GameDetailView: View {
  
  let game: GameModel
  
    var body: some View {
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          HStack(spacing: 2) {
            Image(systemName: "star.fill")
              .foregroundStyle(.yellow)
              .accessibilityHidden(true)
            
            Text(game.ratingText)
              .font(.subheadline)
              .accessibilityLabel(game.ratingAccessibilityLabel)
          }
          
          PosterImage(url: game.posterURL)
            .frame(maxWidth: .infinity)
            .frame(height: 175)
            .padding(.top, 8)
          
          Text(game.gameTitle)
            .font(.system(size: 20, weight: .bold))
            .padding(.top, 8)
          
          Text(game.releaseDateText)
            .font(.caption2)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
      }
      .hidesTabBar()
    }
}

#Preview {
    GameDetailView(
      game: GameModel(
        id: 1,
        posterUrl: "https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg",
        gameTitle: "Grand Theft Auto",
        releaseDate: Date(timeIntervalSince1970: 1_757_635_200),
        rating: 4.9
      )
    )
}
