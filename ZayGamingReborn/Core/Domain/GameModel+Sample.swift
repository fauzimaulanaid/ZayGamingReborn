//
//  GameModel+Sample.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 18/10/26.
//

import Foundation

extension GameModel {

  private static let samplePoster = "https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg"

  static let samples: [GameModel] = [
    GameModel(
      id: 1,
      posterUrl: samplePoster,
      gameTitle: "Grand Theft Auto",
      releaseDate: "Released on 12/09/2025",
      ratingText: "4.9/5.0"
    ),
    GameModel(
      id: 2,
      posterUrl: samplePoster,
      gameTitle: "The Witcher Chronicles",
      releaseDate: "Released on 19/05/2024",
      ratingText: "4.7/5.0"
    ),
    GameModel(
      id: 3,
      posterUrl: samplePoster,
      gameTitle: "Red Dead Frontier",
      releaseDate: "Released on 26/10/2023",
      ratingText: "4.6/5.0"
    ),
    GameModel(
      id: 4,
      posterUrl: samplePoster,
      gameTitle: "Portal Horizons",
      releaseDate: "Released on 09/04/2022",
      ratingText: "4.5/5.0"
    ),
    GameModel(
      id: 5,
      posterUrl: samplePoster,
      gameTitle: "Skyline Racing",
      releaseDate: "Released on 30/11/2021",
      ratingText: "4.2/5.0"
    )
  ]

}
