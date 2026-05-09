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
    @IBOutlet weak var mainCardView: UIStackView!
    @IBOutlet weak var checkmarkImage: UIImageView!
    
    var onInfoTapped: (() -> Void)?
    private var infoButton: UIButton?

    override func awakeFromNib() {
        super.awakeFromNib()

        setupCardUI()
        setupIconBox()

        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .label
        
        traitLabel1.font = .systemFont(ofSize: 13, weight: .medium)
        traitLabel1.textColor = .secondaryLabel
        traitLabel1.adjustsFontSizeToFitWidth = true
        traitLabel1.minimumScaleFactor = 0.80
    }

    override func prepareForReuse() {
        super.prepareForReuse()
    }

    func configureCell(with habit: HabitList, index: Int) {
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 26, weight: .regular)
        iconImage.image = UIImage(systemName: habit.icon, withConfiguration: iconConfig)
        titleLabel.text = habit.title
        
        let traitsText = habit.traits.map { $0.title }.joined(separator: " • ")
        traitLabel1.text = traitsText
        
        let colorIndex = index % 5
        applyTheme(for: colorIndex)
    }
    
    func setSelectionState(isSelected: Bool) {
        if isSelected {
            checkmarkImage.image = UIImage(systemName: "checkmark.circle.fill")
            checkmarkImage.tintColor = AppTheme.darkGreen
        } else {
            checkmarkImage.image = UIImage(systemName: "circle")
            checkmarkImage.tintColor = .systemGray4
        }
    }
}

private extension HabitListCell {
    func setupCardUI() {
        // Card shape on contentView; shadow on cell layer.
        contentView.layer.cornerRadius = 16
        contentView.layer.masksToBounds = true
        contentView.backgroundColor = UIColor.systemGray.withAlphaComponent(0.08)

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.04
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 6
        layer.masksToBounds = false

        // Use layoutMargins on the stack view to create internal padding.
        mainCardView.isLayoutMarginsRelativeArrangement = true
        mainCardView.layoutMargins = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        
        // Find the inner horizontal stack view and reduce its spacing to maximize text width
        if let innerStack = mainCardView.arrangedSubviews.first as? UIStackView {
            innerStack.spacing = 8
            
            // Add Info button
            let infoBtn = UIButton(type: .system)
            infoBtn.setImage(UIImage(systemName: "info.circle"), for: .normal)
            infoBtn.translatesAutoresizingMaskIntoConstraints = false
            infoBtn.addTarget(self, action: #selector(infoButtonTapped), for: .touchUpInside)
            
            NSLayoutConstraint.activate([
                infoBtn.widthAnchor.constraint(equalToConstant: 20),
                infoBtn.heightAnchor.constraint(equalToConstant: 20)
            ])
            
            let count = innerStack.arrangedSubviews.count
            innerStack.insertArrangedSubview(infoBtn, at: count - 1)
            self.infoButton = infoBtn
        }
    }
    
    @objc private func infoButtonTapped() {
        onInfoTapped?()
    }

    func setupIconBox() {
        iconImage.backgroundColor = .white
        iconImage.layer.cornerRadius = 14
        iconImage.clipsToBounds = true
        iconImage.contentMode = .center
        iconImage.tintColor = AppTheme.darkGreen
    }

    func applyTheme(for index: Int) {
        let themes = [
            (bg: UIColor(hex: "#F5EEFE"), iconBg: UIColor(hex: "#EAD7FD"), iconTint: UIColor(hex: "#8B3DFF")), // Purple
            (bg: UIColor(hex: "#FFF4E5"), iconBg: UIColor(hex: "#FFE4C4"), iconTint: UIColor(hex: "#FF8C00")), // Orange
            (bg: UIColor(hex: "#E8F8F5"), iconBg: UIColor(hex: "#D1F2EB"), iconTint: UIColor(hex: "#1ABC9C")), // Green
            (bg: UIColor(hex: "#FDEDEC"), iconBg: UIColor(hex: "#FADBD8"), iconTint: UIColor(hex: "#E74C3C")), // Red/Pink
            (bg: UIColor(hex: "#EBF5FB"), iconBg: UIColor(hex: "#D6EAF8"), iconTint: UIColor(hex: "#3498DB"))  // Blue
        ]
        
        let theme = themes[index % themes.count]
        
        contentView.backgroundColor = theme.bg
        iconImage.backgroundColor = theme.iconBg
        iconImage.tintColor = theme.iconTint
        infoButton?.tintColor = theme.iconTint
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}

