//
//  InfoCardsCollectionViewCell.swift
//  Habit Building App
//
//  Created by GEU on 15/04/26.
//

import UIKit

class InfoCardsCollectionViewCell: UICollectionViewCell {

    // MARK: - OUTLETS
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var tagLabel: TagPaddingLabel!
    @IBOutlet weak var pointsStackView: UIStackView!

    // MARK: - LIFECYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        // Remove old points (VERY IMPORTANT)
        pointsStackView.arrangedSubviews.forEach {
            $0.removeFromSuperview()
        }
    }

    // MARK: - UI SETUP
    private func setupUI() {

        // Title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .label

        // Subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 14)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0

        // Tag Label
        tagLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        tagLabel.textAlignment = .center
        tagLabel.layer.cornerRadius = 12
        tagLabel.clipsToBounds = true

        // Icon
        iconImageView.tintColor = .white
        iconImageView.layer.cornerRadius = 12
        iconImageView.clipsToBounds = true

        // Card Styling
        contentView.layer.cornerRadius = 20
        contentView.clipsToBounds = true

        // Stack View
        pointsStackView.axis = .vertical
        pointsStackView.spacing = 6
        pointsStackView.alignment = .fill
        pointsStackView.distribution = .fill
    }

    // MARK: - CONFIGURE
    func configure(section: HabitSection) {

        titleLabel.text = section.title
        subtitleLabel.text = section.subtitle

        // Clear previous points
        pointsStackView.arrangedSubviews.forEach {
            $0.removeFromSuperview()
        }

        // Add bullet points
        for point in section.points {

            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 14)
            label.textColor = .label
            label.numberOfLines = 0

            // Bullet style (clean like your design)
            label.text = "•  \(point)"

            pointsStackView.addArrangedSubview(label)
        }

        // Apply styling based on type
        applyStyle(type: section.type)
    }

    // MARK: - STYLE HANDLER
    private func applyStyle(type: SectionType) {

        switch type {

        case .positive:
            contentView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)

            iconImageView.backgroundColor = .systemGreen
            iconImageView.image = UIImage(systemName: "brain.fill")

            tagLabel.text = "Positive Impact"
            tagLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.2)
            tagLabel.textColor = .systemGreen

        case .negative:
            contentView.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)

            iconImageView.backgroundColor = .systemRed
            iconImageView.image = UIImage(systemName: "exclamationmark.triangle.fill")

            tagLabel.text = "Negative Impact"
            tagLabel.backgroundColor = UIColor.systemRed.withAlphaComponent(0.2)
            tagLabel.textColor = .systemRed

        case .neutral:
            contentView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)

            iconImageView.backgroundColor = .systemBlue
            iconImageView.image = UIImage(systemName: "lightbulb.fill")

            tagLabel.text = "Practical Guidance"
            tagLabel.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.2)
            tagLabel.textColor = .systemBlue
        }
    }
}
