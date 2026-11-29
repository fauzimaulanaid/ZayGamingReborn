//
//  JustifiedText.swift
//  CommonUI
//
//  Created by Muhammad Fauzi Maulana on 26/10/26.
//

import SwiftUI
#if canImport(UIKit)
import UIKit

public struct JustifiedText: UIViewRepresentable {

  public let text: String
  public var textStyle: UIFont.TextStyle

  public init(text: String, textStyle: UIFont.TextStyle = .subheadline) {
    self.text = text
    self.textStyle = textStyle
  }

  public func makeUIView(context: Context) -> UILabel {
    let label = UILabel()
    label.numberOfLines = 0
    label.textAlignment = .justified
    label.adjustsFontForContentSizeCategory = true
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return label
  }

  public func updateUIView(_ label: UILabel, context: Context) {
    label.text = text
    label.font = .preferredFont(forTextStyle: textStyle)
    label.textColor = .label
  }

  public func sizeThatFits(_ proposal: ProposedViewSize, uiView label: UILabel, context: Context) -> CGSize? {
    guard let width = proposal.width, width.isFinite else { return nil }
    let fitted = label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    return CGSize(width: width, height: fitted.height)
  }

}

#Preview {
  JustifiedText(text: "An open world action game set in the sprawling state of San Andreas, where three criminals pull off dangerous heists while the government tries to stop them.")
    .padding(16)
}
#endif
