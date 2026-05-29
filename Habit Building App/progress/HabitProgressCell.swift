import UIKit

final class HabitProgressCell: UICollectionViewCell {

    static let identifier = "HabitProgressCell"

    private let containerView = UIView()
    private let iconContainerView = UIView()
    private let iconImageView = UIImageView()
    private let chevronImageView = UIImageView()
    private let titleLabel = UILabel()
    private let percentageLabel = UILabel()
    private let insightLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        percentageLabel.text = nil
        insightLabel.text = nil
        iconImageView.image = nil
        percentageLabel.textColor = AppTheme.darkGreen
        iconImageView.tintColor = AppTheme.primaryGreen
        iconContainerView.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.12)
    }

    private func setupUI() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = AppTheme.cardBackground
        containerView.layer.cornerRadius = 18
        containerView.layer.cornerCurve = .continuous
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = AppTheme.cardBorder.cgColor
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.06
        containerView.layer.shadowRadius = 9
        containerView.layer.shadowOffset = CGSize(width: 0, height: 5)
        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])

        iconContainerView.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.12)
        iconContainerView.layer.cornerRadius = 19

        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = AppTheme.primaryGreen

        chevronImageView.image = UIImage(systemName: "chevron.right")
        chevronImageView.tintColor = AppTheme.lightGreen
        chevronImageView.contentMode = .scaleAspectFit

        titleLabel.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.textAlignment = .left
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.78

        percentageLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        percentageLabel.textColor = AppTheme.darkGreen
        percentageLabel.textAlignment = .left
        percentageLabel.numberOfLines = 1
        percentageLabel.adjustsFontSizeToFitWidth = true
        percentageLabel.minimumScaleFactor = 0.62
        percentageLabel.setContentHuggingPriority(.required, for: .vertical)

        insightLabel.font = UIFont.systemFont(ofSize: 12)
        insightLabel.textColor = .secondaryLabel
        insightLabel.numberOfLines = 2
        insightLabel.textAlignment = .left
        insightLabel.setContentHuggingPriority(.defaultLow, for: .vertical)

        [iconContainerView, chevronImageView, titleLabel, percentageLabel, insightLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview($0)
        }

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconContainerView.addSubview(iconImageView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            iconContainerView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            iconContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 14),
            iconContainerView.widthAnchor.constraint(equalToConstant: 38),
            iconContainerView.heightAnchor.constraint(equalToConstant: 38),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainerView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),

            chevronImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            chevronImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -14),
            chevronImageView.widthAnchor.constraint(equalToConstant: 14),
            chevronImageView.heightAnchor.constraint(equalToConstant: 18),

            titleLabel.topAnchor.constraint(equalTo: iconContainerView.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -14),

            percentageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            percentageLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            percentageLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            insightLabel.topAnchor.constraint(equalTo: percentageLabel.bottomAnchor, constant: 3),
            insightLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            insightLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            insightLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -10)
        ])
    }

    func configureInsight(title: String, percent: Int, message: String) {
        configureInsight(title: title, value: "\(percent)%", message: message)
    }

    func configureInsight(title: String, value: String, message: String) {
        titleLabel.text = title
        percentageLabel.text = value
        insightLabel.text = message
    }

    func configureInsight(_ insight: ProgressInsight) {
        titleLabel.text = insight.title
        percentageLabel.text = insight.value
        insightLabel.text = insight.message
        percentageLabel.textColor = insight.tintColor
        iconContainerView.backgroundColor = insight.tintColor.withAlphaComponent(0.12)
        iconImageView.tintColor = insight.tintColor

        switch insight.kind {
        case .missedHabits:
            iconImageView.image = UIImage(systemName: "calendar.badge.exclamationmark")
        case .improvement:
            iconImageView.image = UIImage(systemName: "target")
        case .bestTrait:
            iconImageView.image = UIImage(systemName: "trophy.fill")
        case .consistency:
            iconImageView.image = UIImage(systemName: "chart.line.uptrend.xyaxis")
        }

        accessibilityLabel = "\(insight.title), \(insight.value), \(insight.message)"
        accessibilityTraits = [.button]
    }

    func configureHabit(title: String, completed: Int, total: Int) {
        titleLabel.text = title
        iconImageView.image = UIImage(systemName: "circle.grid.2x2.fill")

        let denominator = max(total, 1)
        let percent = Int((Double(completed) / Double(denominator)) * 100)
        percentageLabel.text = "\(percent)%"
        insightLabel.text = generateInsight(percent: percent)
    }

    private func generateInsight(percent: Int) -> String {
        switch percent {
        case 80...100:
            return "Excellent consistency"
        case 50..<80:
            return "Good progress"
        default:
            return "Keep improving"
        }
    }
}
