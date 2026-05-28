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
    }

    func configureHabit(title: String, completed: Int, total: Int) {
        titleLabel.text = title
        iconImageView.image = UIImage(systemName: "circle.grid.2x2.fill")
        iconImageView.tintColor = AppTheme.primaryGreen
        let percent = total == 0 ? 0 : Int((Double(completed) / Double(total)) * 100)
        percentageLabel.text = "\(percent)%"
        percentageLabel.textColor = AppTheme.progressColor(for: Double(percent))
        insightLabel.text = "\(completed) of \(total) days completed"
    }

    private func setupUI() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = AppTheme.cardBackground
        containerView.layer.cornerRadius = 18
        containerView.layer.cornerCurve = .continuous
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = AppTheme.cardBorder.cgColor
        contentView.addSubview(containerView)

        iconContainerView.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.12)
        iconContainerView.layer.cornerRadius = 22
        iconImageView.contentMode = .scaleAspectFit
        chevronImageView.image = UIImage(systemName: "chevron.right")
        chevronImageView.tintColor = AppTheme.lightGreen

        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.82

        percentageLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        insightLabel.font = UIFont.systemFont(ofSize: 13)
        insightLabel.textColor = .secondaryLabel
        insightLabel.numberOfLines = 2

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
            iconContainerView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            iconContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            iconContainerView.widthAnchor.constraint(equalToConstant: 44),
            iconContainerView.heightAnchor.constraint(equalToConstant: 44),
            iconImageView.centerXAnchor.constraint(equalTo: iconContainerView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22),
            chevronImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 18),
            chevronImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            chevronImageView.widthAnchor.constraint(equalToConstant: 14),
            chevronImageView.heightAnchor.constraint(equalToConstant: 18),
            titleLabel.topAnchor.constraint(equalTo: iconContainerView.bottomAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            percentageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            percentageLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            percentageLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            insightLabel.topAnchor.constraint(equalTo: percentageLabel.bottomAnchor, constant: 6),
            insightLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            insightLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            insightLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -14)
        ])
    }
}
