//
//  HabitRingCell.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit

final class HabitRingCell: UICollectionViewCell {

    static let identifier = "HabitRingCell"

    private let containerView = UIView()
    private let circularView = CircularProgressView()
    private let titleLabel = UILabel()
    private let daysLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {

        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.cornerRadius = 18
        containerView.layer.cornerCurve = .continuous

        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])

        // MARK: - Circular Ring
        circularView.translatesAutoresizingMaskIntoConstraints = false

        // MARK: - Title
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2

        // MARK: - Days
        daysLabel.font = UIFont.systemFont(ofSize: 12)
        daysLabel.textColor = .secondaryLabel
        daysLabel.textAlignment = .center

        [circularView, titleLabel, daysLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview($0)
        }

        NSLayoutConstraint.activate([

            //  Ring
            circularView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            circularView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            circularView.widthAnchor.constraint(equalToConstant: 70),
            circularView.heightAnchor.constraint(equalToConstant: 70),

            // Title
            titleLabel.topAnchor.constraint(equalTo: circularView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),

            // Days
            daysLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            daysLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            daysLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            daysLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -8)
        ])
    }

    func configure(title: String, completed: Int, total: Int, missed: Int = 0, streak: Int = 0) {

        titleLabel.text = title
        daysLabel.text = "\(completed)/\(total) days | \(streak) streak | \(missed) missed"

        let progress = CGFloat(completed) / CGFloat(total)
        circularView.setProgress(progress)
    }
}
