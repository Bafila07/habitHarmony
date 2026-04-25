//
//  HabitListCollectionViewCell.swift
//  Habit Harmony
//
//  Created by GEU on 02/02/26.
//

import UIKit


class HabitListCell: UICollectionViewCell {

    @IBOutlet weak var iconImage: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var traitLabel1: UILabel!
    @IBOutlet weak var traitLabel2: UILabel!
    @IBOutlet weak var traitLabel3: UILabel!
    @IBOutlet weak var mainCardView: UIView!
    @IBOutlet weak var infoButton: UIButton!

    var onInfoTapped: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        
        mainCardView.layer.cornerRadius = 16
        mainCardView.layer.shadowColor = UIColor.black.cgColor
        mainCardView.layer.shadowOpacity = 0.1
        mainCardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        mainCardView.layer.shadowRadius = 8
        mainCardView.backgroundColor = .systemGray6

        infoButton.layer.cornerRadius = 10
        infoButton.clipsToBounds = true
        infoButton.tintColor = .systemBlue
        infoButton.backgroundColor = .white
        infoButton.setImage(
            UIImage(
                systemName: "info.circle",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
            ),
            for: .normal
        )
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onInfoTapped = nil
    }

    @IBAction func infoButtonTapped(_ sender: UIButton) {
        onInfoTapped?()
    }

    func configureCell(with habit: HabitList) {
        iconImage.image = UIImage(systemName: habit.icon)
        titleLabel.text = habit.title
        
        // Safe assignment
        let traits = habit.traits
        
        traitLabel1.text = traits.count > 0 ? traits[0].title : ""
        traitLabel2.text = traits.count > 1 ? traits[1].title : ""
        traitLabel3.text = traits.count > 2 ? traits[2].title : ""
    }
}
