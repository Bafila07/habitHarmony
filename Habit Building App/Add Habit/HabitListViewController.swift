import UIKit

final class HabitListViewController: UIViewController {

    @IBOutlet private weak var habitsCollectionView: UICollectionView!

    var selectedPhase: HabitPhaseType?

    private let dataModel = HabitDataModel.shared
    private var filteredHabits: [HabitList] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupData()
        setupCollectionView()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard
            segue.identifier == "habit_list_to_description",
            let indexPath = sender as? IndexPath,
            let destination = segue.destination as? HabitDescription
        else {
            return
        }

        destination.habit = filteredHabits[indexPath.row]
    }

    private func setupData() {
        guard let phase = selectedPhase else {
            fatalError("Phase not passed")
        }

        filteredHabits = dataModel.getHabits(for: phase)
        navigationItem.title = titleForPhase(phase)
    }

    private func setupCollectionView() {
        habitsCollectionView.register(
            UINib(nibName: "HabitListCell", bundle: nil),
            forCellWithReuseIdentifier: "habit_list_cells"
        )
        habitsCollectionView.dataSource = self
        habitsCollectionView.delegate = self
        habitsCollectionView.setCollectionViewLayout(generateHabitListLayout(), animated: true)
    }

    private func titleForPhase(_ phase: HabitPhaseType) -> String {
        switch phase {
        case .foundational:
            return "Foundational Habits"
        case .growth:
            return "Growth Habits"
        case .responsibility:
            return "Responsibility Habits"
        case .academics:
            return "Academic Habits"
        }
    }

    private func generateHabitListLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { [weak self] _, _ in
            return self?.generateHabitListSection()
        }
    }

    private func generateHabitListSection() -> NSCollectionLayoutSection {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalHeight(1.0)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        item.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(150)
        )
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

        return section
    }
}

// MARK: - UICollectionViewDataSource

extension HabitListViewController: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return filteredHabits.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "habit_list_cells",
            for: indexPath
        ) as! HabitListCell

        let habit = filteredHabits[indexPath.row]
        cell.configureCell(with: habit)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension HabitListViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        performSegue(withIdentifier: "habit_list_to_description", sender: indexPath)
    }
}
