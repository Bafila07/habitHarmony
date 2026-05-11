////
////  HabitRingCell.swift
////  Habit Building App
////
////  Created by GEU on 24/04/26.
////
//
//import UIKit
//
//final class HabitRingCell: UICollectionViewCell {
//
//    static let identifier = "HabitRingCell"
//
//    private let containerView = UIView()
//    private let circularView = CircularProgressView()
//    private let titleLabel = UILabel()
//    private let daysLabel = UILabel()
//    private let metaLabel = UILabel()
//    private let streakLabel = UILabel()
//    private let statusLabel = UILabel()
//    private let chevronImageView = UIImageView()
//
//    override init(frame: CGRect) {
//        super.init(frame: frame)
//        setupUI()
//    }
//
//    required init?(coder: NSCoder) {
//        super.init(coder: coder)
//        setupUI()
//    }
//
//    private func setupUI() {
//
//        containerView.translatesAutoresizingMaskIntoConstraints = false
//        containerView.backgroundColor = AppTheme.cardBackground
//        containerView.layer.cornerRadius = 18
//        containerView.layer.cornerCurve = .continuous
//        containerView.layer.borderWidth = 1
//        containerView.layer.borderColor = AppTheme.cardBorder.cgColor
//        containerView.layer.shadowColor = UIColor.black.cgColor
//        containerView.layer.shadowOpacity = 0.05
//        containerView.layer.shadowRadius = 10
//        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
//
//        contentView.addSubview(containerView)
//
//        NSLayoutConstraint.activate([
//            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
//            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
//            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
//            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
//        ])
//
//        circularView.translatesAutoresizingMaskIntoConstraints = false
//
//        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
//        titleLabel.textAlignment = .left
//        titleLabel.textColor = AppTheme.darkGreen
//        titleLabel.numberOfLines = 2
//
//        daysLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
//        daysLabel.textColor = .secondaryLabel
//        daysLabel.textAlignment = .left
//        daysLabel.numberOfLines = 1
//
//        metaLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
//        metaLabel.textColor = .secondaryLabel
//        metaLabel.textAlignment = .left
//        metaLabel.numberOfLines = 1
//        metaLabel.adjustsFontSizeToFitWidth = true
//        metaLabel.minimumScaleFactor = 0.78
//
//        streakLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
//        streakLabel.textColor = AppTheme.darkGreen
//        streakLabel.textAlignment = .left
//
//        statusLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
//        statusLabel.textAlignment = .center
//        statusLabel.layer.cornerRadius = 11
//        statusLabel.clipsToBounds = true
//        statusLabel.setContentHuggingPriority(.required, for: .horizontal)
//
//        chevronImageView.image = UIImage(systemName: "chevron.right")
//        chevronImageView.tintColor = AppTheme.lightGreen
//        chevronImageView.contentMode = .scaleAspectFit
//
//        [circularView, titleLabel, daysLabel, metaLabel, streakLabel, statusLabel, chevronImageView].forEach {
//            $0.translatesAutoresizingMaskIntoConstraints = false
//            containerView.addSubview($0)
//        }
//
//        NSLayoutConstraint.activate([
//
//            circularView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
//            circularView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
//            circularView.widthAnchor.constraint(equalToConstant: 76),
//            circularView.heightAnchor.constraint(equalToConstant: 76),
//
//            statusLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
//            statusLabel.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -8),
//            statusLabel.heightAnchor.constraint(equalToConstant: 22),
//            statusLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 74),
//
//            chevronImageView.centerYAnchor.constraint(equalTo: statusLabel.centerYAnchor),
//            chevronImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
//            chevronImageView.widthAnchor.constraint(equalToConstant: 12),
//            chevronImageView.heightAnchor.constraint(equalToConstant: 16),
//
//            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
//            titleLabel.leadingAnchor.constraint(equalTo: circularView.trailingAnchor, constant: 16),
//            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: statusLabel.leadingAnchor, constant: -10),
//
//            daysLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
//            daysLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
//            daysLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
//
//            metaLabel.topAnchor.constraint(equalTo: daysLabel.bottomAnchor, constant: 5),
//            metaLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
//            metaLabel.trailingAnchor.constraint(equalTo: daysLabel.trailingAnchor),
//
//            streakLabel.topAnchor.constraint(equalTo: metaLabel.bottomAnchor, constant: 5),
//            streakLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
//            streakLabel.trailingAnchor.constraint(equalTo: daysLabel.trailingAnchor),
//            streakLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -14)
//        ])
//    }
//
//    func configure(title: String, completed: Int, total: Int, missed: Int = 0, streak: Int = 0) {
//
//        titleLabel.text = title
//        daysLabel.text = "\(completed)/\(total) completed days"
//        metaLabel.text = "\(missed) missed"
//        streakLabel.text = "\(streak) day streak"
//        applyStatus(title: "Tracking", color: AppTheme.darkGreen)
//
//        let progress = CGFloat(completed) / CGFloat(total)
//        circularView.setProgress(progress)
//    }
//
//    func configure(with detail: HabitProgressDetail) {
//        titleLabel.text = detail.habit.title
//
//        let elapsed = max(detail.elapsedDays, 1)
//        let percent = detail.completionPercent
//        daysLabel.text = detail.elapsedDays == 0
//            ? "No elapsed scheduled days yet"
//            : "\(detail.completedDays)/\(elapsed) completed days"
//        metaLabel.text = "\(detail.pendingDays) pending • \(detail.missedDays) missed • \(detail.scheduledDays) scheduled"
//        streakLabel.text = detail.currentStreak == 1
//            ? "1 day current streak"
//            : "\(detail.currentStreak) day current streak"
//
//        let color = AppTheme.progressColor(for: percent)
//        circularView.setProgressColor(color)
//        circularView.setProgress(CGFloat(percent / 100), animated: true)
//        applyStatus(for: detail)
//
//        accessibilityLabel = "\(detail.habit.title), \(Int(percent.rounded()))% complete, \(daysLabel.text ?? "")"
//        accessibilityTraits = [.button]
//    }
//
//    private func applyStatus(for detail: HabitProgressDetail) {
//        let today = Calendar.current.startOfDay(for: Date())
//        let isScheduledToday = detail.habit.assignedDates.contains {
//            Calendar.current.isDate($0, inSameDayAs: today)
//        }
//
//        if !isScheduledToday {
//            applyStatus(title: "Scheduled", color: AppTheme.darkGreen)
//            return
//        }
//
//        switch detail.habit.status {
//        case .approved:
//            applyStatus(title: "Done today", color: AppTheme.primaryGreen)
//        case .pendingApproval:
//            applyStatus(title: "Pending", color: AppTheme.warning)
//        case .rejected:
//            applyStatus(title: "Rejected", color: AppTheme.danger)
//        case .notDone:
//            applyStatus(title: "Due today", color: AppTheme.darkGreen)
//        }
//    }
//
//    private func applyStatus(title: String, color: UIColor) {
//        statusLabel.text = title
//        statusLabel.textColor = color
//        statusLabel.backgroundColor = color.withAlphaComponent(0.13)
//    }
//}
