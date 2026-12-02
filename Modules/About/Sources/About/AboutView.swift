//
//  AboutView.swift
//  About
//
//  Created by Muhammad Fauzi Maulana on 20/10/26.
//

import SwiftUI

public struct AboutView: View {

  public init() {}

  public var body: some View {
    ScrollView {
      VStack(spacing: 0) {
        Image("BannerLinkedIn", bundle: .module)
          .resizable()
          .scaledToFill()
          .frame(maxWidth: .infinity)
          .frame(height: 130)
          .clipped()

        Image("FauziProfile", bundle: .module)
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

}

#Preview {
  AboutView()
}
