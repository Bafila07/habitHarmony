import UIKit

class InfoCardsCollectionViewCell: UICollectionViewCell {

    // MARK: - UI Elements (programmatic — no XIB layout needed)
    private let cardView = UIView()
    private let iconContainer = UIView()
    private let iconImageView = UIImageView()
    private let sectionTitleLabel = UILabel()
    private let sectionSubtitleLabel = UILabel()
    private let dividerLine = UIView()
    private let pillLabel = TagPaddingLabel()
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
        cardView.backgroundColor = .white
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

        // ── Divider region: line + pill ──────────────────────────────
        dividerLine.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(dividerLine)

        pillLabel.font = UIFont.systemFont(ofSize: 10, weight: .semibold)
        pillLabel.textAlignment = .center
        pillLabel.layer.cornerRadius = 10
        pillLabel.clipsToBounds = true
        pillLabel.topInset = 4
        pillLabel.bottomInset = 4
        pillLabel.leftInset = 12
        pillLabel.rightInset = 12
        pillLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(pillLabel)

        // ── Bullet Stack ──────────────────────────────────────────────
        bulletStackView.axis = .vertical
        bulletStackView.spacing = 0
        bulletStackView.alignment = .fill
        bulletStackView.distribution = .fill
        bulletStackView.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(bulletStackView)

        // ── Constraints ───────────────────────────────────────────────
        NSLayoutConstraint.activate([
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

            // Divider line
            dividerLine.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 12),
            dividerLine.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 14),
            dividerLine.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -14),
            dividerLine.heightAnchor.constraint(equalToConstant: 1),

            // Pill label centered on divider
            pillLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            pillLabel.centerYAnchor.constraint(equalTo: dividerLine.centerYAnchor),

            // Bullet stack below divider
            bulletStackView.topAnchor.constraint(equalTo: dividerLine.bottomAnchor, constant: 4),
            bulletStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            bulletStackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            bulletStackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -4),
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
        iconContainer.backgroundColor = theme.iconBg
        iconImageView.image = UIImage(systemName: theme.iconName)
        pillLabel.text = theme.pillText.uppercased()
        pillLabel.textColor = theme.pillTextColor
        pillLabel.backgroundColor = theme.pillBg
        dividerLine.backgroundColor = theme.pillBg

        // Build bullet rows
        for point in section.points {
            let row = makeBulletRow(text: point, theme: theme)
            bulletStackView.addArrangedSubview(row)

            // Separator line between bullets (not after last)
            if point != section.points.last {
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
        bulletIcon.tintColor = theme.iconBg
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
        let sep = UIView()
        sep.backgroundColor = UIColor.separator.withAlphaComponent(0.4)
        sep.translatesAutoresizingMaskIntoConstraints = false
        sep.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
        return sep
    }
}

// MARK: - Theme Helper
private struct SectionTheme {
    let iconBg: UIColor
    let iconName: String
    let pillText: String
    let pillTextColor: UIColor
    let pillBg: UIColor
    let bulletIcon: String

    init(for type: SectionType) {
        switch type {
        case .positive:
            iconBg = UIColor.systemGreen
            iconName = "brain.fill"
            pillText = "Positive Impact"
            pillTextColor = UIColor(red: 0.10, green: 0.50, blue: 0.25, alpha: 1)
            pillBg = UIColor.systemGreen.withAlphaComponent(0.12)
            bulletIcon = "checkmark.circle.fill"

        case .negative:
            iconBg = UIColor.systemRed
            iconName = "exclamationmark.triangle.fill"
            pillText = "Negative Impact"
            pillTextColor = UIColor(red: 0.72, green: 0.10, blue: 0.10, alpha: 1)
            pillBg = UIColor.systemRed.withAlphaComponent(0.10)
            bulletIcon = "xmark.circle.fill"

        case .neutral:
            iconBg = UIColor.systemBlue
            iconName = "lightbulb.fill"
            pillText = "Practical Guidance"
            pillTextColor = UIColor(red: 0.10, green: 0.28, blue: 0.75, alpha: 1)
            pillBg = UIColor.systemBlue.withAlphaComponent(0.10)
            bulletIcon = "star.fill"
        }
    }
}
