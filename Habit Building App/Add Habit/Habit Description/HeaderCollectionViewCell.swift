//
//  HeaderCollectionViewCell.swift
//  Habit Building App
//
//  Created by GEU on 15/04/26.
//

import UIKit

class HeaderCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()

        titleLabel.font = UIFont.boldSystemFont(ofSize: 22)

        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.textColor = .gray
        descriptionLabel.numberOfLines = 0

        iconImageView.tintColor = .white
        iconImageView.backgroundColor = .systemBlue
        iconImageView.layer.cornerRadius = 12
        iconImageView.clipsToBounds = true
    }

    func configure(habit: HabitList) {
        titleLabel.text = habit.title
        descriptionLabel.text = habit.description
        iconImageView.image = UIImage(systemName: habit.icon)
    }
}
