//
//  AboutView.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 20/10/26.
//

import SwiftUI

struct AboutView: View {
    var body: some View {
      ScrollView {
        VStack(spacing: 0) {
          Image("BannerLinkedIn")
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: 130)
            .clipped()

          Image("FauziProfile")
            .resizable()
            .scaledToFill()
            .frame(width: 200, height: 200)
            .clipShape(Circle())
            .padding(.top, 32)

          Text("Muhammad Fauzi Maulana")
            .font(.headline)
            .padding(.top)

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
