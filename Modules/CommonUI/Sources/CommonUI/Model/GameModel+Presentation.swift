//
//  GameModel+Presentation.swift
//  CommonUI
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import Foundation

public extension GameModel {

  private static let ratingStyle = FloatingPointFormatStyle<Double>.number
    .precision(.fractionLength(2))
    .locale(Locale(identifier: "en_US_POSIX"))

  private static let releaseDateStyle = Date.VerbatimFormatStyle(
    format: "\(day: .twoDigits)/\(month: .twoDigits)/\(year: .defaultDigits)",
    locale: Locale(identifier: "en_US_POSIX"),
    timeZone: TimeZone(identifier: "UTC")!,
    calendar: Calendar(identifier: .gregorian)
  )

  var releaseDateText: String {
    guard let releaseDate else { return String(localized: "Release date TBA") }
    return String(localized: "Released on \(releaseDate.formatted(Self.releaseDateStyle))")
  }

  var posterURL: URL? {
    guard !posterUrl.isEmpty, var components = URLComponents(string: posterUrl) else { return nil }
    if components.path.hasPrefix("/media/"),
       !components.path.hasPrefix("/media/resize/"),
       !components.path.hasPrefix("/media/crop/") {
      components.path = "/media/resize/640/-/" + components.path.dropFirst("/media/".count)
    }
    return components.url
  }

  var ratingText: String {
    guard let rating else { return String(localized: "Not Rated") }
    return String(localized: "\(rating.formatted(Self.ratingStyle))/5.0")
  }

  var ratingAccessibilityLabel: String {
    guard let rating else { return String(localized: "Not rated") }
    return String(localized: "Rated \(rating.formatted(Self.ratingStyle)) out of 5.0")
  }

}
