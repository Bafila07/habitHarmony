//
//  paddingLabel.swift
//  Habit Building App
//
//  Created by GEU on 16/04/26.
//

import UIKit

class TagPaddingLabel: UILabel {

    var topInset: CGFloat = 4
    var bottomInset: CGFloat = 4
    var leftInset: CGFloat = 10
    var rightInset: CGFloat = 10

    override func drawText(in rect: CGRect) {
        let insets = UIEdgeInsets(top: topInset,
                                 left: leftInset,
                                 bottom: bottomInset,
                                 right: rightInset)
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + leftInset + rightInset,
                      height: size.height + topInset + bottomInset)
    }
}
