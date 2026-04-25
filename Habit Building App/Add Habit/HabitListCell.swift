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
    @IBOutlet weak var traitLabel1: TagPaddingLabel!
    @IBOutlet weak var traitLabel2: TagPaddingLabel!
    @IBOutlet weak var traitLabel3: TagPaddingLabel!
    @IBOutlet weak var mainCardView: UIStackView!
    @IBOutlet weak var infoButton: UIButton!

    var onInfoTapped: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()

        setupCardUI()
        setupTraitCapsules()
        setupIconBox()
        setupInfoButton()
        repositionInfoButton()

        titleLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = .label
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onInfoTapped = nil
    }

    @IBAction func infoButtonTapped(_ sender: UIButton) {
        onInfoTapped?()
    }

    func configureCell(with habit: HabitList) {
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 29, weight: .regular)
        iconImage.image = UIImage(systemName: habit.icon, withConfiguration: iconConfig)
        titleLabel.text = habit.title
        
        let traits = habit.traits
        configureTraitLabel(traitLabel1, trait: traits[safe: 0])
        configureTraitLabel(traitLabel2, trait: traits[safe: 1])
        configureTraitLabel(traitLabel3, trait: traits[safe: 2])
    }
}

private extension HabitListCell {
    func setupCardUI() {
        // Card shape on contentView; shadow on cell layer.
        contentView.layer.cornerRadius = 20
        contentView.layer.masksToBounds = true
//        contentView.backgroundColor = UIColor.systemGray6
        contentView.backgroundColor = UIColor.systemGray.withAlphaComponent(0.08)

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 10
        layer.masksToBounds = false

        // Use layoutMargins on the stack view to create internal padding.
        mainCardView.isLayoutMarginsRelativeArrangement = true
        mainCardView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }

    func setupIconBox() {
        iconImage.backgroundColor = .white
        iconImage.layer.cornerRadius = 16
        iconImage.clipsToBounds = true
        iconImage.contentMode = .center
        iconImage.tintColor = .systemBlue
    }

    func setupInfoButton() {
        var config = UIButton.Configuration.plain()
        let infoSymbolConfig = UIImage.SymbolConfiguration(pointSize: 15, weight: .regular)
        config.image = UIImage(systemName: "info.circle", withConfiguration: infoSymbolConfig)
        config.baseForegroundColor = .secondaryLabel
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        infoButton.configuration = config
        infoButton.backgroundColor = .clear
    }

    func repositionInfoButton() {
        guard let superview = infoButton.superview else { return }

        if let stackView = superview as? UIStackView {
            stackView.removeArrangedSubview(infoButton)
        }

        infoButton.removeFromSuperview()
        contentView.addSubview(infoButton)
        infoButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            infoButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            infoButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            infoButton.widthAnchor.constraint(equalToConstant: 22),
            infoButton.heightAnchor.constraint(equalToConstant: 22)
        ])
    }

    func setupTraitCapsules() {
        [traitLabel1, traitLabel2, traitLabel3].forEach { label in
            label.backgroundColor = UIColor.white.withAlphaComponent(0.6)
            label.layer.borderWidth = 0.8
            label.layer.borderColor = UIColor.systemGray4.cgColor
            
            label.textColor = .systemBlue
            label.font = .systemFont(ofSize: 12, weight: .medium)
            
            label.textAlignment = .center
            label.layer.cornerRadius = 14
            label.layer.masksToBounds = true
            label.numberOfLines = 1
            label.lineBreakMode = .byClipping
            
            label.layer.shadowColor = UIColor.white.cgColor
            label.layer.shadowOpacity = 0.3
            label.layer.shadowOffset = CGSize(width: 0, height: 1)
            label.layer.shadowRadius = 2
            
            
//            label.adjustsFontSizeToFitWidth = true
//            label.minimumScaleFactor = 0.8

            label.topInset = 7
            label.bottomInset = 7
            label.leftInset = 8
            label.rightInset = 8
        }
    }

    func configureTraitLabel(_ label: UILabel, trait: HabitTrait?) {
        guard let trait else {
            label.attributedText = nil
            label.text = nil
            return
        }

        let baseFont = label.font ?? .systemFont(ofSize: 14, weight: .medium)
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        let traitIconImage = UIImage(systemName: trait.icon, withConfiguration: iconConfig)?
            .withTintColor(.secondaryLabel, renderingMode: .alwaysOriginal)

        let attachment = NSTextAttachment()
        attachment.image = traitIconImage
        
        
        // Nudge down slightly so it aligns with text baseline.
//        attachment.bounds = CGRect(x: 0, y: -1, width: baseFont.pointSize - 1, height: baseFont.pointSize - 1)
        attachment.bounds = CGRect(x: 0, y: -2, width: 14, height: 14)
        let attributed = NSMutableAttributedString(attachment: attachment)
        attributed.append(NSAttributedString(string: "  \(trait.title)"))
        label.attributedText = attributed
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}
