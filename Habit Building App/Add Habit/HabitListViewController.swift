//
//  HabitListViewController.swift
//  Habit Harmony
//
//  Created by GEU on 02/02/26.
//

import UIKit

class HabitListViewController: UIViewController, UICollectionViewDelegate {

    @IBOutlet weak var habitsCollectionView: UICollectionView!

    let dataModel = HabitDataModel.shared
        var selectedPhase: HabitPhaseType?
        var filteredHabits: [HabitList] = []
    private var selectedHabit: HabitList?
    private var selectedFrequencyDays: Int = 21
    private let frequencyOptions = [7, 14, 21, 30, 45, 60]
    private weak var frequencyTextField: UITextField?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let phase = selectedPhase else {
            fatalError("Phase not passed")
        }
        
        filteredHabits = dataModel.getHabits(for: phase)
        navigationItem.title = titleForPhase(phase)
        
        habitsCollectionView.register(
            UINib(nibName: "HabitListCell", bundle: nil),
            forCellWithReuseIdentifier: "habit_list_cells"
        )
        
        habitsCollectionView.dataSource = self
        habitsCollectionView.delegate = self
        habitsCollectionView.setCollectionViewLayout(generateHabitListLayout(), animated: true)
        view.backgroundColor = .white
        habitsCollectionView.backgroundColor = .white

    }


    func titleForPhase(_ phase: HabitPhaseType) -> String {
        switch phase {
        case .foundational: return "Foundational Habits"
        case .growth: return "Growth Habits"
        case .responsibility: return "Responsibility Habits"
        case .academics: return "Academic Habits"
        }
    }
}

extension HabitListViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return filteredHabits.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "habit_list_cells", for: indexPath) as! HabitListCell
        let habit = filteredHabits[indexPath.row]
        cell.configureCell(with: habit)
        cell.onInfoTapped = { [weak self] in
            self?.selectedHabit = habit
            self?.performSegue(withIdentifier: "habit_list_to_description", sender: self)
        }
        return cell
    }
    
    func generateHabitListSection() -> NSCollectionLayoutSection {

        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalHeight(1.0)
        )

        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        
        // Space inside each card
        item.contentInsets = NSDirectionalEdgeInsets(
            top: 8,
            leading: 0,
            bottom: 8,
            trailing: 0
        )

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(150)
        )

        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: groupSize,
            subitems: [item]
        )

        let section = NSCollectionLayoutSection(group: group)

        // Space between cards
        section.interGroupSpacing = 12
        
        // Space from screen edges
        section.contentInsets = NSDirectionalEdgeInsets(
            top: 16,
            leading: 16,
            bottom: 16,
            trailing: 16
        )

        return section
    }
    
    func generateHabitListLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { sectionIndex, env in
            return self.generateHabitListSection()
        }
    }

}

extension HabitListViewController {

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        let habit = filteredHabits[indexPath.row]
        showFrequencyPrompt(for: habit)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "habit_list_to_description",
           let destination = segue.destination as? HabitDescription {

            destination.habit = selectedHabit
        }
    }

    private func showFrequencyPrompt(for habit: HabitList) {
        selectedHabit = habit

        let alert = UIAlertController(
            title: "Set Frequency",
            message: "Choose how long this habit should run.",
            preferredStyle: .alert
        )
        alert.addTextField { textField in
            self.frequencyTextField = textField
            textField.placeholder = "Select days"
            textField.text = "\(self.selectedFrequencyDays) days"
            textField.tintColor = .clear
            textField.clearButtonMode = .never
            textField.rightView = self.makeFrequencyMenuButton()
            textField.rightViewMode = .always
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self else { return }
            self.saveHabitToHomeTab()
        })

        present(alert, animated: true)
    }

    private func makeFrequencyMenuButton() -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .secondaryLabel
        button.setImage(UIImage(systemName: "chevron.down"), for: .normal)
        button.showsMenuAsPrimaryAction = true
        button.menu = makeFrequencyMenu()
        button.showsMenuAsPrimaryAction = true
        button.frame = CGRect(x: 0, y: 0, width: 28, height: 28)
        return button
    }

    private func makeFrequencyMenu() -> UIMenu {
        let actions = frequencyOptions.map { days -> UIAction in
            let title = "\(days) days"
            return UIAction(
                title: title,
                state: days == selectedFrequencyDays ? .on : .off
            ) { [weak self] _ in
                self?.selectedFrequencyDays = days
                self?.frequencyTextField?.text = title
                self?.frequencyTextField?.rightView = self?.makeFrequencyMenuButton()
                self?.frequencyTextField?.rightViewMode = .always
            }
        }

        return UIMenu(title: "", options: .singleSelection, children: actions)
    }

    private func saveHabitToHomeTab() {
        guard let habit = selectedHabit else { return }

        let days = max(selectedFrequencyDays, 1)
        let assignedDates = generateDates(for: days)

        if let existingHabit = HabitDataModel.shared.assignedHabit(
            named: habit.title,
            overlapping: assignedDates
        ) {
            showAlreadySavedAlert(for: existingHabit)
            return
        }

        let createdHabit = Habit(
            habitId: UUID().uuidString,
            
            title: habit.title,
            icon:habit.icon,
            status: .notDone,
            assignedDates: assignedDates
        )

        HabitDataModel.shared.addUserHabit(createdHabit)
        HabitStore.shared.addHabit(
            habitId: createdHabit.habitId,
            title: createdHabit.title,
            icon: habit.icon,
            assignedDates: assignedDates
        )
        HabitStore.shared.onHabitsUpdated?()
        showHabitSavedAlert(for: createdHabit)
    }

    private func generateDates(for days: Int) -> [Date] {
        var dates: [Date] = []
        let calendar = Calendar.current
        let today = Date()

        for day in 0..<days {
            if let date = calendar.date(byAdding: .day, value: day, to: today) {
                dates.append(date)
            }
        }

        return dates
    }

    private func showAlreadySavedAlert(for habit: Habit) {
        let alert = UIAlertController(
            title: "Habit Already Assigned",
            message: "\(habit.title) is already assigned for this period.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showHabitSavedAlert(for habit: Habit) {
        let alert = UIAlertController(
            title: "Habit Added",
            message: "\(habit.title) was successfully added.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

}
