//
//  ProgressViewController.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit

final class ProgressViewController: UIViewController {

    @IBOutlet weak var chartContainerView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!

    private let traitChartView = TraitChartView()

    // Header UI
    private let headerView = UIView()
    private let headerTitleLabel = UILabel()
    private let headerChevron = UIImageView()

    // Data
    private var insights: [(title: String, percent: Int, message: String)] = [
        ("Hydration", 50, "Drink more water 💧"),
        ("Fitness", 80, "Great consistency 🏃"),
        ("Learning", 60, "Keep reading 📚"),
        ("Responsibility", 75, "Helping regularly ❤️")
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        setupChart()
        setupHeader()
        setupCollectionView()
        loadData()
    }

    // MARK: - Chart
    private func setupChart() {
        traitChartView.translatesAutoresizingMaskIntoConstraints = false
        chartContainerView.addSubview(traitChartView)

        NSLayoutConstraint.activate([
            traitChartView.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            traitChartView.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            traitChartView.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            traitChartView.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor)
        ])
    }

    // MARK: - Header
    private func setupHeader() {

        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerChevron.translatesAutoresizingMaskIntoConstraints = false

        headerTitleLabel.text = "Today’s Best Activities"
        headerTitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)

        headerChevron.image = UIImage(systemName: "chevron.right")
        headerChevron.tintColor = .systemGray3

        view.addSubview(headerView)
        headerView.addSubview(headerTitleLabel)
        headerView.addSubview(headerChevron)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: chartContainerView.bottomAnchor, constant: 12),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            headerView.heightAnchor.constraint(equalToConstant: 30),

            headerTitleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            headerTitleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            headerChevron.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            headerChevron.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(openAllHabits))
        headerView.addGestureRecognizer(tap)
    }

    @objc private func openAllHabits() {
        let vc = AllHabitsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Data
    private func loadData() {
        traitChartView.configure(with: [
            "Discipline": 80,
            "Consistency": 65,
            "Focus": 72,
            "Order": 30,
            "Awareness": 50,
            "Health": 80,
            "Self-Control": 60,
            "Responsibility": 100
        ])
    }

    // MARK: - CollectionView
    private func setupCollectionView() {

        collectionView.register(
            HabitProgressCell.self,
            forCellWithReuseIdentifier: HabitProgressCell.identifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear

        // ✅ IMPORTANT: Update TOP constraint dynamically
        if let topConstraint = collectionView.constraints.first(where: { $0.firstAttribute == .top }) {
            topConstraint.isActive = false
        }

        collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8).isActive = true
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }
}

extension ProgressViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return insights.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: HabitProgressCell.identifier,
            for: indexPath
        ) as? HabitProgressCell else {
            return UICollectionViewCell()
        }

        let item = insights[indexPath.row]

        cell.configureInsight(
            title: item.title,
            percent: item.percent,
            message: item.message
        )

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        openAllHabits()
    }
}

extension ProgressViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let padding: CGFloat = 16
        let spacing: CGFloat = 12

        let width = (collectionView.bounds.width - (padding * 2 + spacing)) / 2

        return CGSize(width: width, height: 150)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        12
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        12
    }
}
