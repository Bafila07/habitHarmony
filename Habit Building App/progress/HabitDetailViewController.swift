//
//  HabitDetailViewController.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit

final class HabitDetailViewController: UIViewController {

    var habitTitle: String = ""
    var completedDays: Int = 0
    var elapsedDays: Int = 0
    var totalDays: Int = 30
    var missedDays: Int = 0
    var pendingDays: Int = 0
    var currentStreak: Int = 0
    var bestStreak: Int = 0
    var completionPercent: Double = 0

    var completedDayIndices: Set<Int> = []
    var dayStates: [HabitDayState] = []

    private let titleLabel = UILabel()
    private let progressLabel = UILabel()
    private let progressBar = UIProgressView(progressViewStyle: .default)
    private let metricsStackView = UIStackView()
    private let insightLabel = UILabel()
    private let calendarCollectionView: UICollectionView

    init() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        calendarCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        calendarCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = AppTheme.background
        setupUI()
        configureData()
    }

    // MARK: - UI
    private func setupUI() {

        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.textColor = AppTheme.darkGreen

        progressLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        progressLabel.textAlignment = .center
        progressLabel.textColor = AppTheme.darkGreen

        progressBar.progressTintColor = AppTheme.primaryGreen
        progressBar.trackTintColor = AppTheme.lightGreen.withAlphaComponent(0.24)

        metricsStackView.axis = .vertical
        metricsStackView.spacing = 8
        metricsStackView.alignment = .fill
        metricsStackView.distribution = .fillEqually

        insightLabel.font = UIFont.systemFont(ofSize: 14)
        insightLabel.textAlignment = .center
        insightLabel.textColor = .secondaryLabel
        insightLabel.numberOfLines = 0

        calendarCollectionView.backgroundColor = .clear
        calendarCollectionView.translatesAutoresizingMaskIntoConstraints = false
        calendarCollectionView.dataSource = self
        calendarCollectionView.delegate = self
        calendarCollectionView.register(DayCell.self, forCellWithReuseIdentifier: "DayCell")

        [titleLabel, progressLabel, progressBar, metricsStackView, insightLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        view.addSubview(calendarCollectionView)

        NSLayoutConstraint.activate([

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            progressLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            progressLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            progressLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            progressBar.topAnchor.constraint(equalTo: progressLabel.bottomAnchor, constant: 10),
            progressBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            progressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            metricsStackView.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 16),
            metricsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            metricsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            metricsStackView.heightAnchor.constraint(equalToConstant: 92),

            insightLabel.topAnchor.constraint(equalTo: metricsStackView.bottomAnchor, constant: 16),
            insightLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            insightLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            calendarCollectionView.topAnchor.constraint(equalTo: insightLabel.bottomAnchor, constant: 20),
            calendarCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            calendarCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            calendarCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20)
        ])
    }

    // MARK: - Data
    private func configureData() {

        titleLabel.text = habitTitle

        let trackedDays = elapsedDays > 0 ? elapsedDays : totalDays
        progressLabel.text = "\(completedDays) / \(max(trackedDays, 1)) elapsed days completed"

        let progress = Float(completionPercent / 100)
        progressBar.setProgress(progress, animated: true)
        configureMetrics()

        insightLabel.text = generateInsight(percent: Int(completionPercent.rounded()))
    }

    private func configureMetrics() {
        metricsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let firstRow = UIStackView(arrangedSubviews: [
            metricView(title: "Missed", value: "\(missedDays)", color: .systemRed),
            metricView(title: "Pending", value: "\(pendingDays)", color: AppTheme.warning)
        ])
        let secondRow = UIStackView(arrangedSubviews: [
            metricView(title: "Current Streak", value: "\(currentStreak)", color: AppTheme.primaryGreen),
            metricView(title: "Best Streak", value: "\(bestStreak)", color: AppTheme.darkGreen)
        ])

        [firstRow, secondRow].forEach {
            $0.axis = .horizontal
            $0.spacing = 8
            $0.distribution = .fillEqually
            metricsStackView.addArrangedSubview($0)
        }
    }

    private func metricView(title: String, value: String, color: UIColor) -> UIView {
        let container = UIView()
        container.backgroundColor = AppTheme.cardBackground
        container.layer.cornerRadius = 8
        container.layer.borderWidth = 1
        container.layer.borderColor = AppTheme.cardBorder.cgColor

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        valueLabel.textColor = color
        valueLabel.textAlignment = .center

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8)
        ])

        return container
    }

    private func generateInsight(percent: Int) -> String {

        switch percent {
        case 80...100:
            return "Excellent consistency. This habit is becoming dependable."
        case 50..<80:
            return "Good progress. A few more steady days will strengthen it."
        default:
            return "This habit needs a simpler cue and closer parent support."
        }
    }
}

extension HabitDetailViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dayStates.isEmpty ? totalDays : dayStates.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DayCell", for: indexPath) as! DayCell

        if indexPath.row < dayStates.count {
            cell.configure(state: dayStates[indexPath.row])
        } else {
            let isCompleted = completedDayIndices.contains(indexPath.row)
            cell.configure(day: indexPath.row + 1, isCompleted: isCompleted)
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let spacing: CGFloat = 8
        let totalSpacing = spacing * 6

        let width = (collectionView.bounds.width - totalSpacing) / 7
        return CGSize(width: width, height: width)
    }
}

final class DayCell: UICollectionViewCell {

    private let label = UILabel()
    private let iconView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)

        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)

        contentView.addSubview(label)
        contentView.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.contentMode = .scaleAspectFit

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            iconView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            iconView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            iconView.widthAnchor.constraint(equalToConstant: 9),
            iconView.heightAnchor.constraint(equalToConstant: 9)
        ])

        contentView.layer.cornerRadius = 8
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    func configure(day: Int, isCompleted: Bool) {
        label.text = "\(day)"

        if isCompleted {
            contentView.backgroundColor = AppTheme.primaryGreen
            label.textColor = .white
        } else {
            contentView.backgroundColor = .systemGray6
            label.textColor = .label
        }
        iconView.image = nil
    }

    func configure(state: HabitDayState) {
        label.text = "\(state.dayNumber)"
        iconView.image = nil

        switch state.status {
        case .approved:
            contentView.backgroundColor = AppTheme.primaryGreen
            label.textColor = .white
            iconView.image = UIImage(systemName: "checkmark")
            iconView.tintColor = .white
        case .pendingApproval:
            contentView.backgroundColor = AppTheme.warning.withAlphaComponent(0.16)
            label.textColor = AppTheme.warning
            iconView.image = UIImage(systemName: "clock.fill")
            iconView.tintColor = AppTheme.warning
        case .rejected:
            contentView.backgroundColor = AppTheme.danger.withAlphaComponent(0.12)
            label.textColor = AppTheme.danger
            iconView.image = UIImage(systemName: "xmark")
            iconView.tintColor = AppTheme.danger
        case .notDone:
            if state.isFuture {
                contentView.backgroundColor = AppTheme.lightGreen.withAlphaComponent(0.18)
                label.textColor = AppTheme.darkGreen.withAlphaComponent(0.58)
                iconView.image = UIImage(systemName: "lock.fill")
                iconView.tintColor = AppTheme.darkGreen.withAlphaComponent(0.45)
            } else {
                contentView.backgroundColor = UIColor.systemGray6
                label.textColor = .secondaryLabel
            }
        }
    }
}
