import UIKit

class InfoCardsCollectionViewCell: UICollectionViewCell {

    // MARK: - UI Elements (programmatic — no XIB layout needed)
    private let cardView = UIView()
    private let innerWhiteCard = UIView()
    private let iconContainer = UIView()
    private let iconImageView = UIImageView()
    private let sectionTitleLabel = UILabel()
    private let sectionSubtitleLabel = UILabel()
    private let bulletStackView = UIStackView()

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        buildUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildUI()
    }

    // MARK: - Build
    private func buildUI() {
        contentView.backgroundColor = .clear

        // ── Card ──────────────────────────────────────────────────────
        cardView.layer.cornerRadius = 18
        cardView.clipsToBounds = false
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.06
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.shadowRadius = 10
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
        ])

        // ── Inner White Card ──────────────────────────────────────────
        innerWhiteCard.backgroundColor = .white
        innerWhiteCard.layer.cornerRadius = 14
        innerWhiteCard.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(innerWhiteCard)

        // ── Icon Container ────────────────────────────────────────────
        iconContainer.layer.cornerRadius = 22
        iconContainer.clipsToBounds = true
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(iconContainer)

        // ── Icon Image ────────────────────────────────────────────────
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .white
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(iconImageView)

        // ── Section Title ─────────────────────────────────────────────
        sectionTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        sectionTitleLabel.textColor = .label
        sectionTitleLabel.numberOfLines = 1
        sectionTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(sectionTitleLabel)

        // ── Section Subtitle ──────────────────────────────────────────
        sectionSubtitleLabel.font = UIFont.systemFont(ofSize: 12)
        sectionSubtitleLabel.textColor = .secondaryLabel
        sectionSubtitleLabel.numberOfLines = 2
        sectionSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(sectionSubtitleLabel)

        // ── Bullet Stack ──────────────────────────────────────────────
        bulletStackView.axis = .vertical
        bulletStackView.spacing = 0
        bulletStackView.alignment = .fill
        bulletStackView.distribution = .fill
        bulletStackView.translatesAutoresizingMaskIntoConstraints = false
        innerWhiteCard.addSubview(bulletStackView)

        // ── Constraints ───────────────────────────────────────────────
        NSLayoutConstraint.activate([
            // Inner White Card
            innerWhiteCard.topAnchor.constraint(equalTo: sectionSubtitleLabel.bottomAnchor, constant: 14),
            innerWhiteCard.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 8),
            innerWhiteCard.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -8),
            innerWhiteCard.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -8),

            // Icon container: 40×40
            iconContainer.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            iconContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 14),
            iconContainer.widthAnchor.constraint(equalToConstant: 40),
            iconContainer.heightAnchor.constraint(equalToConstant: 40),

            // Icon image centered
            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),

            // Title aligned to icon
            sectionTitleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            sectionTitleLabel.leadingAnchor.constraint(
                equalTo: iconContainer.trailingAnchor, constant: 10),
            sectionTitleLabel.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor, constant: -16),

            // Subtitle below title
            sectionSubtitleLabel.topAnchor.constraint(
                equalTo: sectionTitleLabel.bottomAnchor, constant: 2),
            sectionSubtitleLabel.leadingAnchor.constraint(
                equalTo: iconContainer.trailingAnchor, constant: 10),
            sectionSubtitleLabel.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor, constant: -16),

            // Bullet stack inside innerWhiteCard
            bulletStackView.topAnchor.constraint(equalTo: innerWhiteCard.topAnchor, constant: 4),
            bulletStackView.leadingAnchor.constraint(equalTo: innerWhiteCard.leadingAnchor),
            bulletStackView.trailingAnchor.constraint(equalTo: innerWhiteCard.trailingAnchor),
            bulletStackView.bottomAnchor.constraint(equalTo: innerWhiteCard.bottomAnchor, constant: -4),
        ])
    }

    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        bulletStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }

    // MARK: - Configure
    func configure(section: HabitSection) {
        sectionTitleLabel.text = section.title
        sectionSubtitleLabel.text = section.subtitle

        // Remove old bullets
        bulletStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // Apply style theme
        let theme = SectionTheme(for: section.type)
        cardView.backgroundColor = theme.cardBg
        iconContainer.backgroundColor = theme.iconBg
        iconImageView.image = UIImage(systemName: theme.iconName)
        iconImageView.tintColor = theme.iconTint

        // Build bullet rows
        for (index, point) in section.points.enumerated() {
            let row = makeBulletRow(text: point, theme: theme)
            bulletStackView.addArrangedSubview(row)

            // Separator line between bullets (not after last)
            if index < section.points.count - 1 {
                let sep = makeSeparator()
                bulletStackView.addArrangedSubview(sep)
            }
        }
    }

    // MARK: - Helpers
    private func makeBulletRow(text: String, theme: SectionTheme) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let bulletIcon = UIImageView()
        bulletIcon.image = UIImage(systemName: theme.bulletIcon)
        bulletIcon.tintColor = theme.iconTint
        bulletIcon.contentMode = .scaleAspectFit
        bulletIcon.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: 13)
        label.textColor = .label
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(bulletIcon)
        container.addSubview(label)

        NSLayoutConstraint.activate([
            bulletIcon.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            bulletIcon.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            bulletIcon.widthAnchor.constraint(equalToConstant: 18),
            bulletIcon.heightAnchor.constraint(equalToConstant: 18),

            label.leadingAnchor.constraint(equalTo: bulletIcon.trailingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 11),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -11),
        ])

        return container
    }

    private func makeSeparator() -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let line = UIView()
        line.backgroundColor = UIColor.separator.withAlphaComponent(0.3)
        line.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(line)
        
        NSLayoutConstraint.activate([
            line.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 42), // 14 (icon padding) + 18 (icon width) + 10 (text spacing)
            line.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
            line.topAnchor.constraint(equalTo: container.topAnchor),
            line.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 1.0 / traitCollection.displayScale)
        ])
        
        return container
    }
}

// MARK: - Theme Helper
private struct SectionTheme {
    let iconBg: UIColor
    let cardBg: UIColor
    let iconTint: UIColor
    let iconName: String
    let bulletIcon: String

    init(for type: SectionType) {
        switch type {
        case .positive:
            iconBg = UIColor(hex: "#D1F2EB") // Light Green
            cardBg = UIColor(hex: "#E8F8F5")
            iconTint = UIColor(hex: "#1ABC9C")
            iconName = "brain.fill"
            bulletIcon = "checkmark.circle.fill"

        case .negative:
            iconBg = UIColor(hex: "#FADBD8") // Light Red
            cardBg = UIColor(hex: "#FDEDEC")
            iconTint = UIColor(hex: "#E74C3C")
            iconName = "exclamationmark.triangle.fill"
            bulletIcon = "xmark.circle.fill"

        case .neutral:
            iconBg = UIColor(hex: "#EAD7FD") // Light Purple
            cardBg = UIColor(hex: "#F5EEFE")
            iconTint = UIColor(hex: "#8B3DFF")
            iconName = "lightbulb.fill"
            bulletIcon = "star.fill"
        }
    }
}
