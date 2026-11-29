//
//  AboutView.swift
//  About
//
//  Created by Muhammad Fauzi Maulana on 20/10/26.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public struct AboutView: View {

  public init() {}

  public var body: some View {
    ScrollView {
      VStack(spacing: 0) {
        bannerImage()
          .resizable()
          .scaledToFill()
          .frame(maxWidth: .infinity)
          .frame(height: 130)
          .clipped()

        profileImage()
          .resizable()
          .scaledToFill()
          .frame(width: 200, height: 200)
          .clipShape(Circle())
          .padding(.top, 32)
          .accessibilityLabel("Profile photo of Muhammad Fauzi Maulana")

        Text("Muhammad Fauzi Maulana")
          .font(.headline)
          .padding(.top, 16)

        Text("Android Developer")
          .font(.subheadline)
          .padding(.top, 4)

        Text(verbatim: "muhammadfauzi1933@gmail.com")
          .font(.caption)
          .padding(.top, 4)
      }
    }
  }

  private func bannerImage() -> Image {
    image(named: "BannerLinkedIn")
  }

  private func profileImage() -> Image {
    image(named: "FauziProfile")
  }

  private func image(named name: String) -> Image {
    #if canImport(UIKit)
    if let uiImage = UIImage(named: name, in: .module, with: nil) {
      return Image(uiImage: uiImage)
    }
    if let url = Bundle.module.url(forResource: name, withExtension: "jpg"),
       let uiImage = UIImage(contentsOfFile: url.path) {
      return Image(uiImage: uiImage)
    }
    if let uiImage = UIImage(named: name) {
      return Image(uiImage: uiImage)
    }
    #endif
    return Image(name, bundle: .module)
  }

}

#Preview {
  AboutView()
}
