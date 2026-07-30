//
//  HabitPhaseViewController.swift
//  Habit Harmony
//
//  Created by GEU on 02/02/26.
//

import UIKit

class HabitPhaseViewController: UIViewController {

    @IBOutlet weak var phaseCollectionView: UICollectionView!
    
    let dataModel = HabitDataModel.shared
    var phases: [HabitPhase] = []
    var selectedPhase: HabitPhaseType?
    var initialStartDate: Date?

    override func viewDidLoad() {
        super.viewDidLoad()

        // Load data
        phases = dataModel.getPhases()

        // CollectionView setup
        phaseCollectionView.dataSource = self
        phaseCollectionView.delegate = self

        phaseCollectionView.backgroundColor = AppTheme.groupedBackground
        phaseCollectionView.showsVerticalScrollIndicator = false
        view.backgroundColor = AppTheme.groupedBackground
        phaseCollectionView.backgroundColor = AppTheme.groupedBackground
        
        registerCell()
        configureAddButton()

        // Apply compositional layout
        phaseCollectionView.setCollectionViewLayout(generateLayout(), animated: false)
        observeHabitChanges()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        phases = dataModel.getPhases()
        phaseCollectionView.reloadData()
    }

    func registerCell() {

        phaseCollectionView.register(
            UINib(nibName: "HabitPhasesCell", bundle: nil),
            forCellWithReuseIdentifier: "habit_phases_cell"
        )

        phaseCollectionView.register(
            UINib(nibName: "PhasesTitleCell", bundle: nil),
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: "PhasesTitleCell"
        )
    }

    private func observeHabitChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(habitDataChanged),
            name: .habitDataDidChange,
            object: nil
        )
    }

    @objc private func habitDataChanged() {
        phases = dataModel.getPhases()
        phaseCollectionView.reloadData()
    }

    private func configureAddButton() {
        let addButton = navigationItem.rightBarButtonItem ?? UIBarButtonItem(
            barButtonSystemItem: .add,
            target: nil,
            action: nil
        )
        addButton.target = self
        addButton.action = #selector(addCustomHabitTapped)
        navigationItem.rightBarButtonItem = addButton
    }

    @objc private func addCustomHabitTapped() {
        let customHabitVC = CustomHabitFormViewController()
        customHabitVC.onHabitCreated = { [weak self] habit in
            self?.phaseCollectionView.reloadData()
            self?.presentDurationSheet(for: habit)
        }

        let navigation = UINavigationController(rootViewController: customHabitVC)
        navigation.modalPresentationStyle = .pageSheet

        if let sheet = navigation.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }

        present(navigation, animated: true)
    }

    private func presentDurationSheet(for habit: HabitList) {
        let frequencyVC = FrequencySelectionViewController()
        frequencyVC.selectedHabits = [habit]
        frequencyVC.startDate = Calendar.current.startOfDay(for: initialStartDate ?? Date())
        frequencyVC.onSuccess = { [weak self] in
            self?.phaseCollectionView.reloadData()
        }
        frequencyVC.modalPresentationStyle = .pageSheet

        if let sheet = frequencyVC.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }

        present(frequencyVC, animated: true)
    }
}

extension HabitPhaseViewController: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return phases.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "habit_phases_cell",
            for: indexPath
        ) as! HabitPhasesCell

        let phase = phases[indexPath.row]
        cell.configureCell(
            with: phase,
            progressSummary: dataModel.phaseProgressSummary(for: phase.type)
        )

        return cell
    }

    // Header

//    func collectionView(_ collectionView: UICollectionView,
//                        viewForSupplementaryElementOfKind kind: String,
//                        at indexPath: IndexPath) -> UICollectionReusableView {
//
//        let headerView = collectionView.dequeueReusableSupplementaryView(
//            ofKind: kind,
//            withReuseIdentifier: "PhasesTitleCell",
//            for: indexPath
//        ) as! PhasesTitleCell
//
//        headerView.configure(with: "Choose Phase")
//
//        return headerView
//    }
}

extension HabitPhaseViewController {

    func generatePhaseSection() -> NSCollectionLayoutSection {

        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalHeight(1.0)
        )

        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        item.contentInsets = NSDirectionalEdgeInsets(
            top: 10,
            leading: 16,
            bottom: 10,
            trailing: 16
        )

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(190)
        )

        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: groupSize,
            subitems: [item]
        )

        let section = NSCollectionLayoutSection(group: group)

        section.contentInsets = NSDirectionalEdgeInsets(
            top: 20,
            leading: 0,
            bottom: 24,
            trailing: 0
        )

        section.boundarySupplementaryItems = []

        return section
    }

    func generateLayout() -> UICollectionViewLayout {

        return UICollectionViewCompositionalLayout { sectionIndex, env in
            return self.generatePhaseSection()
        }
    }
}

extension HabitPhaseViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {

        let phase = phases[indexPath.row]
        selectedPhase = phase.type

        performSegue(withIdentifier: "phases_to_habits", sender: self)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "phases_to_habits" {

            let vc = segue.destination as! HabitListViewController
            vc.selectedPhase = selectedPhase
            vc.initialStartDate = initialStartDate
        }
    }
}
