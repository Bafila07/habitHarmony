//
//  FrequencySelectionViewController.swift
//  Habit Building App
//

import UIKit

class FrequencySelectionViewController: UIViewController {

    var selectedHabits: [HabitList] = []
    var isUpdatingExisting: Bool = false
    var startDate: Date = Calendar.current.startOfDay(for: Date())
    var onSuccess: (() -> Void)?
    
    private let frequencies = [
        (days: 7, title: "7 Days", sub: "Build streak", icon: "calendar"),
        (days: 14, title: "14 Days", sub: "Stay consistent", icon: "calendar"),
        (days: 21, title: "21 Days", sub: "Form a habit", icon: "calendar"),
        (days: 30, title: "30 Days", sub: "Make it a lifestyle", icon: "calendar"),
        (days: -1, title: "Custom", sub: "Choose duration", icon: "arrow.triangle.2.circlepath")
    ]
    
    private var selectedDays: Int = 7
    private var customSelectedDates: [DateComponents] = []
    private var optionsStack: UIStackView!
    private var optionButtons: [UIView] = []
    private var rangeLabel: UILabel!
    private var applyButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        startDate = Calendar.current.startOfDay(for: startDate)
        view.backgroundColor = .systemBackground
        setupUI()
    }
    
    private func setupUI() {
        let primaryColor = AppTheme.darkGreen
        
        // Header
        let headerIconBox = UIView()
        headerIconBox.backgroundColor = AppTheme.softGreenBackground
        headerIconBox.layer.cornerRadius = 12
        headerIconBox.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerIconBox)
        
        let headerIcon = UIImageView(image: UIImage(systemName: "calendar"))
        headerIcon.tintColor = primaryColor
        headerIcon.contentMode = .scaleAspectFit
        headerIcon.translatesAutoresizingMaskIntoConstraints = false
        headerIconBox.addSubview(headerIcon)
        
        let titleLabel = UILabel()
        titleLabel.text = "Set duration for \(selectedHabits.count) habits"
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        let subLabel = UILabel()
        subLabel.text = "Choose how long you want to focus."
        subLabel.font = .systemFont(ofSize: 15, weight: .regular)
        subLabel.textColor = .secondaryLabel
        subLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subLabel)
        
        // Options Grid
        let gridStack = UIStackView()
        gridStack.axis = .vertical
        gridStack.spacing = 16
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gridStack)
        
        let row1 = UIStackView()
        row1.axis = .horizontal
        row1.spacing = 16
        row1.distribution = .fillEqually
        
        let row2 = UIStackView()
        row2.axis = .horizontal
        row2.spacing = 16
        row2.distribution = .fillEqually
        
        let row3 = UIStackView()
        row3.axis = .horizontal
        row3.spacing = 16
        row3.distribution = .fillEqually
        
        for (i, freq) in frequencies.enumerated() {
            let card = createOptionCard(freq: freq)
            optionButtons.append(card)
            if i < 2 {
                row1.addArrangedSubview(card)
            } else if i < 4 {
                row2.addArrangedSubview(card)
            } else {
                row3.addArrangedSubview(card)
            }
        }
        
        gridStack.addArrangedSubview(row1)
        gridStack.addArrangedSubview(row2)
        gridStack.addArrangedSubview(row3)
        
        // Summary View
        let summaryView = UIView()
        summaryView.backgroundColor = AppTheme.softGreenBackground
        summaryView.layer.cornerRadius = 20
        summaryView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(summaryView)
        
        let summaryTitle = UILabel()
        summaryTitle.text = "\(selectedHabits.count) habits ready"
        summaryTitle.font = .systemFont(ofSize: 16, weight: .bold)
        
        let summarySub = UILabel()
        let names = selectedHabits.map { $0.title }
        if names.count > 3 {
            summarySub.text = names.prefix(3).joined(separator: ", ") + " and \(names.count - 3) more"
        } else {
            summarySub.text = names.joined(separator: ", ")
        }
        summarySub.font = .systemFont(ofSize: 13, weight: .medium)
        summarySub.textColor = .secondaryLabel
        summarySub.numberOfLines = 2
        summarySub.lineBreakMode = .byTruncatingTail

        rangeLabel = UILabel()
        rangeLabel.font = .systemFont(ofSize: 13, weight: .bold)
        rangeLabel.textColor = AppTheme.darkGreen
        rangeLabel.numberOfLines = 1
        rangeLabel.adjustsFontSizeToFitWidth = true
        rangeLabel.minimumScaleFactor = 0.82

        let textStack = UIStackView(arrangedSubviews: [summaryTitle, summarySub, rangeLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.translatesAutoresizingMaskIntoConstraints = false
        summaryView.addSubview(textStack)
        
        let iconsStack = UIStackView()
        iconsStack.axis = .horizontal
        iconsStack.spacing = -10
        iconsStack.translatesAutoresizingMaskIntoConstraints = false
        summaryView.addSubview(iconsStack)
        
        let themes = [
            (bg: UIColor(hex: "#F5EEFE"), iconBg: UIColor(hex: "#EAD7FD"), iconTint: UIColor(hex: "#8B3DFF")),
            (bg: UIColor(hex: "#FFF4E5"), iconBg: UIColor(hex: "#FFE4C4"), iconTint: UIColor(hex: "#FF8C00")),
            (bg: UIColor(hex: "#E8F8F5"), iconBg: UIColor(hex: "#D1F2EB"), iconTint: UIColor(hex: "#1ABC9C")),
            (bg: UIColor(hex: "#FDEDEC"), iconBg: UIColor(hex: "#FADBD8"), iconTint: UIColor(hex: "#E74C3C")),
            (bg: UIColor(hex: "#EBF5FB"), iconBg: UIColor(hex: "#D6EAF8"), iconTint: UIColor(hex: "#3498DB"))
        ]
        
        for (i, habit) in selectedHabits.prefix(5).enumerated() {
            let iconBox = UIView()
            let theme = themes[i % 5]
            iconBox.backgroundColor = theme.iconBg
            iconBox.layer.cornerRadius = 16
            iconBox.layer.borderWidth = 3
            iconBox.layer.borderColor = AppTheme.softGreenBackground.cgColor
            iconBox.translatesAutoresizingMaskIntoConstraints = false
            
            let iconImg = UIImageView(image: UIImage(systemName: habit.icon))
            iconImg.tintColor = theme.iconTint
            iconImg.contentMode = .scaleAspectFit
            iconImg.translatesAutoresizingMaskIntoConstraints = false
            iconBox.addSubview(iconImg)
            
            NSLayoutConstraint.activate([
                iconBox.widthAnchor.constraint(equalToConstant: 32),
                iconBox.heightAnchor.constraint(equalToConstant: 32),
                iconImg.centerXAnchor.constraint(equalTo: iconBox.centerXAnchor),
                iconImg.centerYAnchor.constraint(equalTo: iconBox.centerYAnchor),
                iconImg.widthAnchor.constraint(equalToConstant: 18),
                iconImg.heightAnchor.constraint(equalToConstant: 18)
            ])
            iconsStack.addArrangedSubview(iconBox)
        }
        
        applyButton = UIButton(type: .system)
        applyButton.backgroundColor = primaryColor
        applyButton.setTitle("Start \(selectedHabits.count) Habits", for: .normal)
        applyButton.setTitleColor(.white, for: .normal)
        applyButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        applyButton.layer.cornerRadius = 20
        applyButton.layer.shadowColor = primaryColor.cgColor
        applyButton.layer.shadowOpacity = 0.3
        applyButton.layer.shadowOffset = CGSize(width: 0, height: 8)
        applyButton.layer.shadowRadius = 12
        applyButton.translatesAutoresizingMaskIntoConstraints = false
        applyButton.addTarget(self, action: #selector(applyTapped), for: .touchUpInside)
        
        let arrowIcon = UIImageView(image: UIImage(systemName: "arrow.right"))
        arrowIcon.tintColor = .white
        arrowIcon.translatesAutoresizingMaskIntoConstraints = false
        applyButton.addSubview(arrowIcon)
        
        view.addSubview(applyButton)
        
        NSLayoutConstraint.activate([
            headerIconBox.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            headerIconBox.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            headerIconBox.widthAnchor.constraint(equalToConstant: 44),
            headerIconBox.heightAnchor.constraint(equalToConstant: 44),
            
            headerIcon.centerXAnchor.constraint(equalTo: headerIconBox.centerXAnchor),
            headerIcon.centerYAnchor.constraint(equalTo: headerIconBox.centerYAnchor),
            headerIcon.widthAnchor.constraint(equalToConstant: 24),
            headerIcon.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.topAnchor.constraint(equalTo: headerIconBox.topAnchor, constant: -2),
            titleLabel.leadingAnchor.constraint(equalTo: headerIconBox.trailingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            subLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subLabel.leadingAnchor.constraint(equalTo: headerIconBox.trailingAnchor, constant: 16),
            subLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            gridStack.topAnchor.constraint(equalTo: headerIconBox.bottomAnchor, constant: 32),
            gridStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            gridStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            row1.heightAnchor.constraint(equalToConstant: 110),
            row2.heightAnchor.constraint(equalToConstant: 110),
            row3.heightAnchor.constraint(equalToConstant: 110),
            
            summaryView.topAnchor.constraint(equalTo: gridStack.bottomAnchor, constant: 32),
            summaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            summaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            summaryView.heightAnchor.constraint(equalToConstant: 94),
            
            iconsStack.leadingAnchor.constraint(equalTo: summaryView.leadingAnchor, constant: 16),
            iconsStack.centerYAnchor.constraint(equalTo: summaryView.centerYAnchor),
            
            textStack.leadingAnchor.constraint(equalTo: iconsStack.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: summaryView.trailingAnchor, constant: -16),
            textStack.centerYAnchor.constraint(equalTo: summaryView.centerYAnchor),
            
            applyButton.topAnchor.constraint(equalTo: summaryView.bottomAnchor, constant: 24),
            applyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            applyButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            applyButton.heightAnchor.constraint(equalToConstant: 60),
            
            arrowIcon.centerYAnchor.constraint(equalTo: applyButton.centerYAnchor),
            arrowIcon.trailingAnchor.constraint(equalTo: applyButton.trailingAnchor, constant: -20),
            arrowIcon.widthAnchor.constraint(equalToConstant: 20),
            arrowIcon.heightAnchor.constraint(equalToConstant: 20)
        ])

        updateSelection()
    }
    
    private func createOptionCard(freq: (days: Int, title: String, sub: String, icon: String)) -> UIView {
        let card = UIView()
        card.layer.cornerRadius = 20
        card.backgroundColor = .systemBackground
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.04
        card.layer.shadowOffset = CGSize(width: 0, height: 4)
        card.layer.shadowRadius = 12
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.systemGray5.cgColor
        card.translatesAutoresizingMaskIntoConstraints = false
        card.tag = freq.days
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(optionTapped(_:)))
        card.addGestureRecognizer(tap)
        
        let icon = UIImageView(image: UIImage(systemName: freq.icon))
        icon.tintColor = .secondaryLabel
        icon.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(icon)
        
        let title = UILabel()
        title.text = freq.title
        title.font = .systemFont(ofSize: 16, weight: .bold)
        title.textAlignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(title)
        
        let sub = UILabel()
        sub.text = freq.sub
        sub.font = .systemFont(ofSize: 12, weight: .medium)
        sub.textColor = .secondaryLabel
        sub.textAlignment = .center
        sub.numberOfLines = 1
        sub.adjustsFontSizeToFitWidth = true
        sub.minimumScaleFactor = 0.8
        sub.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(sub)
        
        let check = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        check.tintColor = AppTheme.darkGreen
        check.isHidden = true
        check.tag = 999
        check.backgroundColor = .white
        check.layer.cornerRadius = 12
        check.clipsToBounds = true
        check.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(check)
        
        NSLayoutConstraint.activate([
            icon.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            icon.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            icon.widthAnchor.constraint(equalToConstant: 24),
            icon.heightAnchor.constraint(equalToConstant: 24),
            
            title.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 10),
            title.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            
            sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
            sub.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 8),
            sub.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -8),
            
            check.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            check.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            check.widthAnchor.constraint(equalToConstant: 24),
            check.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        return card
    }
    
    @objc private func optionTapped(_ sender: UITapGestureRecognizer) {
        guard let card = sender.view else { return }
        if card.tag == -1 {
            // Open UICalendarView picker
            presentCalendarPicker()
        } else {
            selectedDays = card.tag
            updateSelection()
        }
    }
    
    private func presentCalendarPicker() {
        let calendarVC = CustomCalendarViewController()
        calendarVC.initialDates = customSelectedDates
        calendarVC.startDate = startDate
        calendarVC.onDone = { [weak self] dates in
            guard let self = self else { return }
            self.customSelectedDates = dates
            self.selectedDays = -1
            self.updateSelection()
        }
        
        let nav = UINavigationController(rootViewController: calendarVC)
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.large()]
        }
        present(nav, animated: true)
    }
    
    private func updateSelection() {
        let primaryColor = AppTheme.darkGreen
        
        for card in optionButtons {
            let isSelected = (card.tag == selectedDays) || (card.tag == -1 && ![7,14,21,30].contains(selectedDays))
            
            UIView.animate(withDuration: 0.2) {
                if isSelected {
                    card.layer.borderColor = primaryColor.cgColor
                    card.layer.borderWidth = 2
                    card.backgroundColor = primaryColor.withAlphaComponent(0.08)
                    card.layer.shadowOpacity = 0.15
                    card.layer.shadowColor = primaryColor.cgColor
                    card.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
                } else {
                    card.layer.borderColor = UIColor.systemGray5.cgColor
                    card.layer.borderWidth = 1
                    card.backgroundColor = .systemBackground
                    card.layer.shadowOpacity = 0.04
                    card.layer.shadowColor = UIColor.black.cgColor
                    card.transform = .identity
                }
            }
            
            if let icon = card.subviews.first(where: { $0 is UIImageView && $0.tag != 999 }) as? UIImageView {
                icon.tintColor = isSelected ? primaryColor : .secondaryLabel
            }
            
            if let check = card.viewWithTag(999) {
                check.isHidden = !isSelected
            }
        }

        updateRangeSummary()
    }
    
    @objc private func applyTapped() {
        var successfullyScheduled: [HabitList] = []
        var skippedHabits: [HabitList] = []
        
        let assignedDates: [Date]
        if selectedDays == -1 {
            // Custom dates
            assignedDates = customSelectedDates
                .compactMap { Calendar.current.date(from: $0) }
                .map { Calendar.current.startOfDay(for: $0) }
                .sorted()
            if assignedDates.isEmpty {
                let alert = UIAlertController(title: "No Dates Selected", message: "Please select at least one date for your custom frequency.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
                return
            }
        } else {
            let days = max(selectedDays, 1)
            assignedDates = generateDates(for: days)
        }
        
        for habit in selectedHabits {
            
            if isUpdatingExisting {
                let normalizedTitle = habit.title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                if let existing = HabitDataModel.shared.getUserAddedHabits().first(where: { $0.title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == normalizedTitle }) {
                    HabitDataModel.shared.removeUserHabit(habitId: existing.habitId)
                    HabitStore.shared.removeHabit(habitId: existing.habitId)
                }
            } else {
                if let _ = HabitDataModel.shared.assignedHabit(named: habit.title, overlapping: assignedDates) {
                    skippedHabits.append(habit)
                    continue
                }
            }
            
            let createdHabit = Habit(
                habitId: UUID().uuidString,
                title: habit.title,
                icon: habit.icon,
                status: .notDone,
                assignedDates: assignedDates,
                templateId: habit.id
            )
            HabitDataModel.shared.addUserHabit(createdHabit)
            HabitStore.shared.addHabit(
                habitId: createdHabit.habitId,
                title: createdHabit.title,
                icon: habit.icon,
                assignedDates: assignedDates
            )
            successfullyScheduled.append(habit)
        }
        
        if successfullyScheduled.isEmpty {
            let alert = UIAlertController(title: "Already Assigned", message: "All selected habits are already assigned for this period.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        HabitStore.shared.onHabitsUpdated?()
        onSuccess?()
        
        let successVC = HabitsScheduledViewController()
        successVC.scheduledHabits = successfullyScheduled
        successVC.scheduledDateRangeText = dateRangeText(for: assignedDates)
        successVC.modalPresentationStyle = .fullScreen
        present(successVC, animated: true)
        
        if !skippedHabits.isEmpty {
            // Optional: Handle partial success notification if needed
        }
    }
    
    private func generateDates(for days: Int) -> [Date] {
        var dates: [Date] = []
        let calendar = Calendar.current
        let startDate = Calendar.current.startOfDay(for: self.startDate)
        for day in 0..<days {
            if let date = calendar.date(byAdding: .day, value: day, to: startDate) {
                dates.append(date)
            }
        }
        return dates
    }

    private func selectedDateRange() -> [Date] {
        if selectedDays == -1 {
            return customSelectedDates
                .compactMap { Calendar.current.date(from: $0) }
                .map { Calendar.current.startOfDay(for: $0) }
                .sorted()
        }

        return generateDates(for: max(selectedDays, 1))
    }

    private func updateRangeSummary() {
        guard rangeLabel != nil else { return }
        let selectedDates = selectedDateRange()

        if selectedDays == -1 && selectedDates.isEmpty {
            rangeLabel.text = "Choose custom dates"
            return
        }

        rangeLabel.text = dateRangeText(for: selectedDates)
    }

    private func dateRangeText(for dates: [Date]) -> String {
        let sortedDates = dates.map { Calendar.current.startOfDay(for: $0) }.sorted()
        guard let start = sortedDates.first, let end = sortedDates.last else {
            return "No dates selected"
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

class CustomCalendarViewController: UIViewController, UICalendarSelectionMultiDateDelegate, UITextFieldDelegate {
    var initialDates: [DateComponents] = []
    var startDate: Date = Calendar.current.startOfDay(for: Date())
    var onDone: (([DateComponents]) -> Void)?
    
    private let calendarView = UICalendarView()
    private let daysTextField = UITextField()
    private var selectionBehavior: UICalendarSelectionMultiDate!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        startDate = Calendar.current.startOfDay(for: startDate)
        view.backgroundColor = .systemBackground
        title = "Select Custom Dates"
        
        setupUI()
    }
    
    private func setupUI() {
        let inputContainer = UIView()
        inputContainer.backgroundColor = .secondarySystemBackground
        inputContainer.layer.cornerRadius = 10
        inputContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(inputContainer)
        
        let promptLabel = UILabel()
        promptLabel.text = "How many days?"
        promptLabel.font = .systemFont(ofSize: 16, weight: .medium)
        promptLabel.translatesAutoresizingMaskIntoConstraints = false
        inputContainer.addSubview(promptLabel)
        
        daysTextField.placeholder = "e.g., 5"
        daysTextField.keyboardType = .numberPad
        daysTextField.borderStyle = .roundedRect
        daysTextField.delegate = self
        daysTextField.addTarget(self, action: #selector(daysChanged), for: .editingChanged)
        daysTextField.translatesAutoresizingMaskIntoConstraints = false
        inputContainer.addSubview(daysTextField)
        
        calendarView.translatesAutoresizingMaskIntoConstraints = false
        calendarView.calendar = Calendar.current
        calendarView.locale = Locale.current
        
        selectionBehavior = UICalendarSelectionMultiDate(delegate: self)
        selectionBehavior.selectedDates = initialDates
        calendarView.selectionBehavior = selectionBehavior
        view.addSubview(calendarView)
        
        let doneButton = UIButton(type: .system)
        doneButton.setTitle("Done", for: .normal)
        doneButton.backgroundColor = AppTheme.darkGreen
        doneButton.setTitleColor(.white, for: .normal)
        doneButton.layer.cornerRadius = 14
        doneButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(doneButton)
        
        NSLayoutConstraint.activate([
            inputContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            inputContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            inputContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            inputContainer.heightAnchor.constraint(equalToConstant: 60),
            
            promptLabel.leadingAnchor.constraint(equalTo: inputContainer.leadingAnchor, constant: 16),
            promptLabel.centerYAnchor.constraint(equalTo: inputContainer.centerYAnchor),
            
            daysTextField.trailingAnchor.constraint(equalTo: inputContainer.trailingAnchor, constant: -16),
            daysTextField.centerYAnchor.constraint(equalTo: inputContainer.centerYAnchor),
            daysTextField.widthAnchor.constraint(equalToConstant: 80),
            daysTextField.heightAnchor.constraint(equalToConstant: 40),
            
            calendarView.topAnchor.constraint(equalTo: inputContainer.bottomAnchor, constant: 16),
            calendarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            calendarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            doneButton.topAnchor.constraint(equalTo: calendarView.bottomAnchor, constant: 24),
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            doneButton.heightAnchor.constraint(equalToConstant: 54)
        ])
    }
    
    @objc private func daysChanged() {
        guard let text = daysTextField.text, let days = Int(text), days > 0 else { return }
        var dates: [DateComponents] = []
        let calendar = Calendar.current
        let startDate = Calendar.current.startOfDay(for: self.startDate)
        
        for i in 0..<days {
            if let date = calendar.date(byAdding: .day, value: i, to: startDate) {
                let comps = calendar.dateComponents([.year, .month, .day], from: date)
                dates.append(comps)
            }
        }
        selectionBehavior.selectedDates = dates
    }
    
    @objc private func doneTapped() {
        onDone?(selectionBehavior.selectedDates)
        dismiss(animated: true)
    }
    
    func multiDateSelection(_ selection: UICalendarSelectionMultiDate, didSelectDate dateComponents: DateComponents) {
        // Optional: Update text field if they manually add beyond target? 
        // For now, keeping it simple as requested.
    }
    
    func multiDateSelection(_ selection: UICalendarSelectionMultiDate, didDeselectDate dateComponents: DateComponents) {
        guard let text = daysTextField.text, let targetDays = Int(text), targetDays > 0 else { return }
        
        var currentDates = selection.selectedDates
        let calendar = Calendar.current
        
        if currentDates.count < targetDays {
            // Find the latest selected date, or default to today
            var maxDate = Date()
            let validDates = currentDates.compactMap { calendar.date(from: $0) }
            if let max = validDates.max() {
                maxDate = max
            }
            
            var dateCursor = maxDate
            while currentDates.count < targetDays {
                // Look at the next day
                if let next = calendar.date(byAdding: .day, value: 1, to: dateCursor) {
                    dateCursor = next
                    let comps = calendar.dateComponents([.year, .month, .day], from: next)
                    
                    // Only add if it's not already in the array
                    if !currentDates.contains(where: { $0.year == comps.year && $0.month == comps.month && $0.day == comps.day }) {
                        currentDates.append(comps)
                    }
                } else {
                    break
                }
            }
            selection.selectedDates = currentDates
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
