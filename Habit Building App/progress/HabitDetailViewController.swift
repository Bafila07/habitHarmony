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
    var totalDays: Int = 30

    // Sample completed days (you can replace later with real data)
    private var completedDayIndices: Set<Int> = [0,1,2,4,5,7,10,11,15,18,20,22]

    private let titleLabel = UILabel()
    private let progressLabel = UILabel()
    private let progressBar = UIProgressView(progressViewStyle: .default)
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

        view.backgroundColor = .systemBackground
        setupUI()
        configureData()
    }

    // MARK: - UI
    private func setupUI() {

        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        titleLabel.textAlignment = .center

        progressLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        progressLabel.textAlignment = .center

        progressBar.progressTintColor = UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0)
        progressBar.trackTintColor = .systemGray5

        insightLabel.font = UIFont.systemFont(ofSize: 14)
        insightLabel.textAlignment = .center
        insightLabel.textColor = .secondaryLabel
        insightLabel.numberOfLines = 0

        calendarCollectionView.backgroundColor = .clear
        calendarCollectionView.translatesAutoresizingMaskIntoConstraints = false
        calendarCollectionView.dataSource = self
        calendarCollectionView.delegate = self
        calendarCollectionView.register(DayCell.self, forCellWithReuseIdentifier: "DayCell")

        [titleLabel, progressLabel, progressBar, insightLabel].forEach {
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

            insightLabel.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 16),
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

        progressLabel.text = "\(completedDays) / \(totalDays) days completed"

        let progress = Float(completedDays) / Float(totalDays)
        progressBar.setProgress(progress, animated: true)

        insightLabel.text = generateInsight(percent: Int(progress * 100))
    }

    private func generateInsight(percent: Int) -> String {

        switch percent {
        case 80...100:
            return "Excellent consistency! You're building a strong habit 🚀"
        case 50..<80:
            return "Good progress! Keep pushing forward 💪"
        default:
            return "You're getting started. Stay consistent 🔄"
        }
    }
}

extension HabitDetailViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return totalDays
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DayCell", for: indexPath) as! DayCell

        let isCompleted = completedDayIndices.contains(indexPath.row)
        cell.configure(day: indexPath.row + 1, isCompleted: isCompleted)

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

    override init(frame: CGRect) {
        super.init(frame: frame)

        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)

        contentView.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])

        contentView.layer.cornerRadius = 8
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    func configure(day: Int, isCompleted: Bool) {
        label.text = "\(day)"

        if isCompleted {
            contentView.backgroundColor = UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0)
            label.textColor = .white
        } else {
            contentView.backgroundColor = .systemGray6
            label.textColor = .label
        }
    }
}
