//
//  AddHabitTableViewController.swift
//  Habit Harmony
//

//made changes by priyanshu bafila
//made changes by nandini khandelwal

import UIKit

final class AddHabitTableViewController: UITableViewController {

    enum HabitFormMode {
        case add
        case edit
    }

    var mode: HabitFormMode = .add
    var habitTemplate: HabitList?
    var initialSelectedPeriod: Int?
    var initialStartDate: Date?

    private var selectedPeriod: Int = 21

    @IBOutlet weak var habitNameTextField: UITextField!
    @IBOutlet weak var habitDescriptionTextField: UITextField!
    @IBOutlet weak var periodButton: UIButton!

    private var scheduleStartDate: Date {
        Calendar.current.startOfDay(for: initialStartDate ?? Date())
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        if let initialSelectedPeriod, initialSelectedPeriod > 0 {
            selectedPeriod = initialSelectedPeriod
        }

        setupNavigationBar()
        setupUI()
        populateFromTemplateIfNeeded()
    }

    private func setupNavigationBar() {
        navigationItem.title = "Add Habit"

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "checkmark"),
            style: .prominent,
            target: self,
            action: #selector(doneTapped)
        )
    }

    @objc private func cancelTapped() {
        presentingViewController?.presentingViewController?.dismiss(animated: true)
    }

    @objc private func doneTapped() {
        guard let name = habitNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            !name.isEmpty
        else {
            print("DEBUG: name is empty, returning")
            return
        }
        let description = habitDescriptionTextField.text ?? ""

        let assignedDates = generateDates(for: selectedPeriod)

        if let existingHabit = HabitDataModel.shared.assignedHabit(
            named: name,
            overlapping: assignedDates
        ) {
            showDuplicateHabitAlert(for: existingHabit)
            return
        }

        switch mode {

        case .add:
            let createdHabit = Habit(
                habitId: UUID().uuidString,
                title: name,
                icon: habitTemplate?.icon ?? "star.fill",
                status: .notDone,
                assignedDates: assignedDates,
                templateId: habitTemplate?.id
            )

            HabitDataModel.shared.addUserHabit(createdHabit)
            HabitStore.shared.addHabit(
                habitId: createdHabit.habitId,
                title: name,
                icon: createdHabit.icon,
                assignedDates: assignedDates
            )

        case .edit:
            guard var updatedHabit = habitTemplate else { return }
            updatedHabit.title = name
            updatedHabit.description = description
            //            updatedHabit.periodInDays = selectedPeriod
            HabitDataModel.shared.updateHabit(updatedHabit)

            let todayHabit = Habit(
                habitId: updatedHabit.id,
                title: name,
                icon: updatedHabit.icon,
                status: .notDone,
                assignedDates: assignedDates,
                templateId: updatedHabit.id
            )
            HabitDataModel.shared.addUserHabit(todayHabit)
            HabitStore.shared.addHabit(
                habitId: updatedHabit.id,
                title: name,
                icon: updatedHabit.icon,
                assignedDates: assignedDates
            )
        }

        showHabitAddedAlert(named: name)

    }

    private func setupUI() {
        configurePeriodButton()
        setupPeriodMenu()
    }

    private func populateFromTemplateIfNeeded() {
        guard let habit = habitTemplate else { return }
        habitNameTextField.text = habit.title
        habitDescriptionTextField.text = habit.description
        //        selectedPeriod = habit.periodInDays
        updatePeriodButton()
    }

    private func generateDates(for days: Int) -> [Date] {
        var dates: [Date] = []
        let calendar = Calendar.current
        let startDate = scheduleStartDate
        for i in 0..<days {
            if let date = calendar.date(byAdding: .day, value: i, to: startDate) {
                dates.append(date)
            }
        }
        return dates
    }

    private func showCustomPeriodAlert() {
        let alert = UIAlertController(
            title: "Custom Period",
            message: "Enter number of days",
            preferredStyle: .alert
        )
        alert.addTextField { textField in
            textField.placeholder = "e.g. 10"
            textField.keyboardType = .numberPad
        }
        let confirmAction = UIAlertAction(title: "Confirm", style: .default) { _ in
            if let text = alert.textFields?.first?.text,
                let days = Int(text), days > 0
            {
                self.selectedPeriod = days
                self.updatePeriodButton()
            }
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        alert.addAction(confirmAction)
        alert.addAction(cancelAction)
        present(alert, animated: true)
    }

    private func showDuplicateHabitAlert(for habit: Habit) {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"

        let sortedDates = habit.assignedDates.sorted()
        let endDateText = sortedDates.last.map { formatter.string(from: $0) } ?? "this period"

        let alert = UIAlertController(
            title: "Habit Already Assigned",
            message:
                "\(habit.title) is already assigned until \(endDateText). Delete it first before assigning it again.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showHabitAddedAlert(named name: String) {
        let dates = generateDates(for: selectedPeriod)
        let alert = UIAlertController(
            title: "Habit Added",
            message: "\(name) has been added for \(selectedPeriod) days (\(dateRangeText(for: dates))).",
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default) { _ in
                self.dismiss(animated: true)
            })

        present(alert, animated: true)
    }

    private func dateRangeText(for dates: [Date]) -> String {
        let sortedDates = dates.map { Calendar.current.startOfDay(for: $0) }.sorted()
        guard let start = sortedDates.first, let end = sortedDates.last else {
            return "no dates"
        }

        let startFormatter = DateFormatter()
        let endFormatter = DateFormatter()

        if Calendar.current.component(.year, from: start) == Calendar.current.component(.year, from: end) {
            startFormatter.dateFormat = "MMM d"
            endFormatter.dateFormat = "MMM d, yyyy"
        } else {
            startFormatter.dateFormat = "MMM d, yyyy"
            endFormatter.dateFormat = "MMM d, yyyy"
        }

        if Calendar.current.isDate(start, inSameDayAs: end) {
            return endFormatter.string(from: start)
        }

        return "\(startFormatter.string(from: start)) - \(endFormatter.string(from: end))"
    }
}

extension AddHabitTableViewController {

    private func configurePeriodButton() {
        var config = UIButton.Configuration.plain()
        config.title = "\(selectedPeriod) days"
        config.image = UIImage(systemName: "chevron.up.chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 6
        periodButton.configuration = config
    }

    private func setupPeriodMenu() {
        let values = [7, 14, 21, 30, 45, 60]

        var actions = values.map { value in
            UIAction(title: "\(value) days") { _ in
                self.selectedPeriod = value
                self.updatePeriodButton()
            }
        }

        let customAction = UIAction(title: "Custom") { _ in
            self.showCustomPeriodAlert()
        }
        actions.append(customAction)

        periodButton.menu = UIMenu(options: .singleSelection, children: actions)
        periodButton.showsMenuAsPrimaryAction = true
    }

    private func updatePeriodButton() {
        periodButton.configuration?.title = "\(selectedPeriod) days"
    }
}
