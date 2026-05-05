//
//  AllHabitsViewController.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit

final class AllHabitsViewController: UIViewController {

    private let collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewFlowLayout()
    )

    private let progressManager = ProgressManager.shared
    private var habits: [HabitProgressDetail] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "All Habits"

        setupCollectionView()
        reloadHabits()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadHabits()
    }
    
    private func reloadHabits() {
        habits = progressManager.habitDetails()
        collectionView.reloadData()
    }

    private func setupCollectionView() {

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        collectionView.register(
            HabitRingCell.self,
            forCellWithReuseIdentifier: HabitRingCell.identifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }
}

extension AllHabitsViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return habits.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: HabitRingCell.identifier,
            for: indexPath
        ) as? HabitRingCell else {
            return UICollectionViewCell()
        }

        let item = habits[indexPath.row]

        cell.configure(
            title: item.habit.title,
            completed: item.completedDays,
            total: max(item.elapsedDays, 1),
            missed: item.missedDays,
            streak: item.currentStreak
        )

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {

        let item = habits[indexPath.row]

        let vc = HabitDetailViewController()
        vc.habitTitle = item.habit.title
        vc.completedDays = item.completedDays
        vc.totalDays = max(item.elapsedDays, 1)
        vc.missedDays = item.missedDays
        vc.pendingDays = item.pendingDays
        vc.currentStreak = item.currentStreak
        vc.bestStreak = item.bestStreak
        vc.completionPercent = item.completionPercent
        vc.completedDayIndices = Set(
            item.habit.assignedDates.enumerated().compactMap { index, date in
                item.habit.status(for: date) == .approved ? index : nil
            }
        )

        navigationController?.pushViewController(vc, animated: true)
    }
}

extension AllHabitsViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let padding: CGFloat = 16
        let spacing: CGFloat = 12

        let availableWidth = collectionView.bounds.width
        let totalSpacing = (padding * 2) + spacing

        let width = (availableWidth - totalSpacing) / 2

        return CGSize(width: width, height: 160) // slightly taller for ring
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
}
