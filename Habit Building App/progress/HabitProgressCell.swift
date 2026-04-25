//
//  HabitProgressCell.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit

final class HabitProgressCell: UICollectionViewCell {

    static let identifier = "HabitProgressCell"

    private let containerView = UIView()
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
    }

    private func setupUI() {

        // MARK: - Container
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.cornerRadius = 18
        containerView.layer.cornerCurve = .continuous

        // Better shadow performance
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.05
        containerView.layer.shadowRadius = 6
        containerView.layer.shadowOffset = CGSize(width: 0, height: 3)

        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])

        // MARK: - Title
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1

        // MARK: - Percentage
        percentageLabel.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        percentageLabel.textColor = UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0)
        percentageLabel.textAlignment = .center

        // Prevent weird compression
        percentageLabel.setContentHuggingPriority(.required, for: .vertical)

        // MARK: - Insight
        insightLabel.font = UIFont.systemFont(ofSize: 13)
        insightLabel.textColor = .secondaryLabel
        insightLabel.numberOfLines = 2
        insightLabel.textAlignment = .center

        insightLabel.setContentHuggingPriority(.defaultLow, for: .vertical)

        [titleLabel, percentageLabel, insightLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview($0)
        }

        NSLayoutConstraint.activate([

            // Title (TOP)
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),

            // Percentage (CENTER AREA - slightly above center for balance)
            percentageLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            percentageLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor, constant: -4),

            // Insight (BOTTOM)
            insightLabel.topAnchor.constraint(equalTo: percentageLabel.bottomAnchor, constant: 6),
            insightLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            insightLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            insightLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -10)
        ])
    }

    // MARK: - Insight Mode
    func configureInsight(title: String, percent: Int, message: String) {
        titleLabel.text = title
        percentageLabel.text = "\(percent)%"
        insightLabel.text = message
    }

    // MARK: - Habit Mode (AllHabits screen)
    func configureHabit(title: String, completed: Int, total: Int) {

        titleLabel.text = title

        let percent = Int((Double(completed) / Double(total)) * 100)
        percentageLabel.text = "\(percent)%"

        insightLabel.text = generateInsight(percent: percent)
    }

    private func generateInsight(percent: Int) -> String {
        switch percent {
        case 80...100:
            return "Excellent consistency 🚀"
        case 50..<80:
            return "Good progress 💪"
        default:
            return "Keep improving 🔄"
        }
    }
}
