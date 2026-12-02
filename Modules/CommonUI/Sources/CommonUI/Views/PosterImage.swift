//
//  PosterImage.swift
//  CommonUI
//
//  Created by Muhammad Fauzi Maulana on 24/10/26.
//

import SwiftUI
import CachedAsyncImage

public struct PosterImage: View {

  public let url: URL?
  public var cornerRadius: CGFloat

  public init(url: URL?, cornerRadius: CGFloat = 14) {
    self.url = url
    self.cornerRadius = cornerRadius
  }

  public var body: some View {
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
