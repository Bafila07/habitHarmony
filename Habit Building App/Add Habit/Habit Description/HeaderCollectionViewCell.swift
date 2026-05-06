import UIKit

class HeaderCollectionViewCell: UICollectionViewCell {

    // MARK: - Outlets (kept for XIB compatibility but unused in layout)
    @IBOutlet weak var iconContainerView: UIView?
    @IBOutlet weak var iconImageView: UIImageView?
    @IBOutlet weak var titleLabel: UILabel?
    @IBOutlet weak var descriptionLabel: UILabel?

    // MARK: - Programmatic UI
    private let cardView = UIView()
    private let iconBg = UIView()
    private let iconImg = UIImageView()
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()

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

        // Card
        cardView.backgroundColor = AppTheme.cardBackground
        cardView.layer.cornerRadius = 18
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.06
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.shadowRadius = 10
        cardView.clipsToBounds = false
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)

        // Icon background
        iconBg.backgroundColor = AppTheme.darkGreen
        iconBg.layer.cornerRadius = 16
        iconBg.clipsToBounds = true
        iconBg.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(iconBg)

        // Icon image
        iconImg.contentMode = .scaleAspectFit
        iconImg.tintColor = .white
        iconImg.translatesAutoresizingMaskIntoConstraints = false
        iconBg.addSubview(iconImg)

        // Name label
        nameLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        nameLabel.textColor = AppTheme.darkGreen
        nameLabel.numberOfLines = 1
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(nameLabel)

        // Subtitle label
        subtitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            // Card pins to contentView
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            // Icon bg: 52×52, left-padded, vertically centered
            iconBg.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            iconBg.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            iconBg.widthAnchor.constraint(equalToConstant: 52),
            iconBg.heightAnchor.constraint(equalToConstant: 52),

            // Icon image centered in icon bg
            iconImg.centerXAnchor.constraint(equalTo: iconBg.centerXAnchor),
            iconImg.centerYAnchor.constraint(equalTo: iconBg.centerYAnchor),
            iconImg.widthAnchor.constraint(equalToConstant: 30),
            iconImg.heightAnchor.constraint(equalToConstant: 30),

            // Name label
            nameLabel.leadingAnchor.constraint(equalTo: iconBg.trailingAnchor, constant: 14),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 18),

            // Subtitle label
            subtitleLabel.leadingAnchor.constraint(equalTo: iconBg.trailingAnchor, constant: 14),
            subtitleLabel.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor, constant: -16),
            subtitleLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            subtitleLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -18),
        ])
    }

    // MARK: - Configure
    func configure(habit: HabitList, themeIndex: Int) {
        nameLabel.text = habit.title
        subtitleLabel.text = habit.description
        
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 26, weight: .regular)
        iconImg.image = UIImage(systemName: habit.icon, withConfiguration: iconConfig)
        
        let themes = [
            (bg: UIColor(hex: "#F5EEFE"), iconBg: UIColor(hex: "#EAD7FD"), iconTint: UIColor(hex: "#8B3DFF")), // Purple
            (bg: UIColor(hex: "#FFF4E5"), iconBg: UIColor(hex: "#FFE4C4"), iconTint: UIColor(hex: "#FF8C00")), // Orange
            (bg: UIColor(hex: "#E8F8F5"), iconBg: UIColor(hex: "#D1F2EB"), iconTint: UIColor(hex: "#1ABC9C")), // Green
            (bg: UIColor(hex: "#FDEDEC"), iconBg: UIColor(hex: "#FADBD8"), iconTint: UIColor(hex: "#E74C3C")), // Red/Pink
            (bg: UIColor(hex: "#EBF5FB"), iconBg: UIColor(hex: "#D6EAF8"), iconTint: UIColor(hex: "#3498DB"))  // Blue
        ]
        let theme = themes[themeIndex % themes.count]
        
        iconBg.backgroundColor = theme.iconBg
        iconImg.tintColor = theme.iconTint
    }
}
