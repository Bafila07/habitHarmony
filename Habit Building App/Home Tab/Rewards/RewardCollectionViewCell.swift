//
//  RewardListCollectionViewCell.swift
//  reward Cells
//
//  Created by Aakash Singh Ranswal on 16/03/26.
//

import UIKit

class RewardCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var iconContainerView: UIView!
    @IBOutlet weak var iconLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        // Card Styling
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 18
        contentView.layer.borderWidth = 1.0
        contentView.layer.borderColor = UIColor.systemGray6.cgColor

        // Shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 12
        layer.shadowOpacity = 0.05
        layer.masksToBounds = false
        contentView.layer.masksToBounds = true

        // Icon Container Styling
        iconContainerView.layer.cornerRadius = 20
        iconContainerView.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.98, alpha: 1.0)
        iconContainerView.layer.borderWidth = 1.0
        iconContainerView.layer.borderColor = UIColor.systemGray6.cgColor

        // Status Label (TagPaddingLabel) Styling
        statusLabel.layer.cornerRadius = 12
        statusLabel.clipsToBounds = true
    }

    func configure(with reward: Reward) {
        titleLabel.text = reward.name
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 2

        let count = reward.redeemCount

        if count == 0 {
            statusLabel.text = "Not claimed"
            statusLabel.textColor = .secondaryLabel
            statusLabel.backgroundColor = UIColor.systemGray6.withAlphaComponent(0.5)
        } else {
            statusLabel.text = count == 1 ? "Claimed" : "Claimed ×\(count)"
            statusLabel.textColor = UIColor(red: 0.22, green: 0.55, blue: 0.34, alpha: 1.0)  // Forest Green
            statusLabel.backgroundColor = UIColor(red: 0.92, green: 0.98, blue: 0.94, alpha: 1.0)  // Light Mint
        }

        statusLabel.font = .systemFont(ofSize: 10.5, weight: .medium)

        // Icon
        iconLabel.text = "⭐"
    }
}
