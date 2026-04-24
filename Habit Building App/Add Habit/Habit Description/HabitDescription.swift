//
//  HabitDescription.swift
//  Habit Harmony
//
//  Created by GEU on 12/02/26.
//

//
//  HabitDescription.swift
//  Habit Harmony
//

import UIKit

class HabitDescription: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {

    // MARK: - DATA
    var habit: HabitList?

    @IBOutlet weak var collectionView: UICollectionView!

    enum Section {
        case header
        case info(HabitSection)
    }

    var sections: [Section] = []

    // MARK: - LIFECYCLE
    override func viewDidLoad() {
        super.viewDidLoad()

        setupCollectionView()
        registerCells()
        configureSections()
    }

    // MARK: - SETUP
    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self

        // ✅ Use Compositional Layout (clean & modern)
        collectionView.collectionViewLayout = generateLayout()
    }

    private func registerCells() {
        collectionView.register(
            UINib(nibName: "HeaderCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "HeaderCell"
        )

        collectionView.register(
            UINib(nibName: "InfoCardsCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "InfoCardsCollectionViewCell"
        )
    }

    private func configureSections() {
        guard let habit = habit else { return }

        sections = [
            .header,
            .info(habit.whyItMatters),
            .info(habit.ifIgnored),
            .info(habit.parentTips),
        ]

        collectionView.reloadData()
    }

    // MARK: - DATASOURCE
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int)
        -> Int
    {
        return sections.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        let currentSection = sections[indexPath.item]

        switch currentSection {

        case .header:
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "HeaderCell",
                    for: indexPath
                ) as? HeaderCollectionViewCell
            else {
                return UICollectionViewCell()
            }

            if let habit = habit {
                cell.configure(habit: habit)
            }

            return cell

        case .info(let sectionData):
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "InfoCardsCollectionViewCell",
                    for: indexPath
                ) as? InfoCardsCollectionViewCell
            else {
                return UICollectionViewCell()
            }

            // ✅ FIXED METHOD NAME
            cell.configure(section: sectionData)

            return cell
        }
    }

    // MARK: - LAYOUT (Compositional)
    func generateLayout() -> UICollectionViewLayout {

        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(220)
        )

        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: itemSize,
            subitems: [item]
        )

        let section = NSCollectionLayoutSection(group: group)

        // 🔥 Better spacing (matches your UI)
        section.interGroupSpacing = 20
        section.contentInsets = NSDirectionalEdgeInsets(
            top: 16,
            leading: 16,
            bottom: 24,
            trailing: 16
        )

        return UICollectionViewCompositionalLayout(section: section)
    }

    // MARK: - ACTIONS
    @IBAction func addHabitTapped(_ sender: UIButton) {
        // Walk up to the root presenter (TabBarController) to avoid double-present crash
        var presenter: UIViewController = self
        while let parent = presenter.parent { presenter = parent }
        guard presenter.presentedViewController == nil else { return }
        performSegue(withIdentifier: "habit_description_to_add_habit", sender: nil)
    }

    // MARK: - NAVIGATION
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "habit_description_to_add_habit",
            let navController = segue.destination as? UINavigationController,
            let addHabitVC = navController.topViewController as? AddHabitTableViewController
        {

            addHabitVC.mode = .edit
            addHabitVC.habitTemplate = habit
        }
    }
}
