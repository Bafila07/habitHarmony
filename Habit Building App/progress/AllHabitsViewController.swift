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

    private var habits: [(title: String, completed: Int, total: Int)] = [
        ("Morning Run", 22, 28),
        ("Reading", 18, 28),
        ("Pack your bag", 25, 28),
        ("Help Mom", 25, 28)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "All Habits"

        setupCollectionView()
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

        // ✅ IMPORTANT: Register NEW ring cell
        collectionView.register(
            HabitRingCell.self,
            forCellWithReuseIdentifier: HabitRingCell.identifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
    }

    // 🔥 Ensures correct sizing after layout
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

        let habit = habits[indexPath.row]

        // ✅ USE RING CELL CONFIG
        cell.configure(
            title: habit.title,
            completed: habit.completed,
            total: habit.total
        )

        return cell
    }

    // ✅ Navigation to detail screen
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {

        let habit = habits[indexPath.row]

        let vc = HabitDetailViewController()
        vc.habitTitle = habit.title
        vc.completedDays = habit.completed
        vc.totalDays = habit.total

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


