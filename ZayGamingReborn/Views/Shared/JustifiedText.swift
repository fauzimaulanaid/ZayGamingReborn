//
//  JustifiedText.swift
//  ZayGamingReborn
//
//  Created by Muhammad Fauzi Maulana on 26/10/26.
//

import SwiftUI
import UIKit


struct JustifiedText: UIViewRepresentable {

  let text: String
  var textStyle: UIFont.TextStyle = .subheadline

  func makeUIView(context: Context) -> UILabel {
    let label = UILabel()
    label.numberOfLines = 0
    label.textAlignment = .justified
    label.adjustsFontForContentSizeCategory = true
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return label
  }

  func updateUIView(_ label: UILabel, context: Context) {
    label.text = text
    label.font = .preferredFont(forTextStyle: textStyle)
    label.textColor = .label
  }

  func sizeThatFits(_ proposal: ProposedViewSize, uiView label: UILabel, context: Context) -> CGSize? {
    guard let width = proposal.width, width.isFinite else { return nil }
    let fitted = label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    return CGSize(width: width, height: fitted.height)
  }

}

#Preview {
  JustifiedText(text: "An open world action game set in the sprawling state of San Andreas, where three criminals pull off dangerous heists while the government tries to stop them.")
    .padding(16)
}
