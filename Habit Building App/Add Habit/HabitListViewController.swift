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
    var initialStartDate: Date?
    var filteredHabits: [HabitList] = []
    
    // Multi-selection state
    var selectedHabits: [HabitList] = []
    var isStackExpanded: Bool = false
    
    // UI Elements for bottom view
    private var bottomSelectionView: UIView!
    private var selectedCountLabel: UILabel!
    private var stackContainer: UIScrollView!
    private var stackHeightConstraint: NSLayoutConstraint!
    private var setFrequencyButton: UIButton!
    private var bottomViewBottomConstraint: NSLayoutConstraint!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let phase = selectedPhase else {
            assertionFailure("Phase was not injected during navigation transition")
            navigationController?.popViewController(animated: true)
            return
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
        view.backgroundColor = AppTheme.groupedBackground
        habitsCollectionView.backgroundColor = .clear

        setupBottomSelectionView()
    }


    func titleForPhase(_ phase: HabitPhaseType) -> String {
        switch phase {
        case .foundational: return "Foundational Habits"
        case .growth: return "Growth Habits"
        case .responsibility: return "Responsibility Habits"
        case .academics: return "Academic Habits"
        }
    }

    private var scheduleStartDate: Date {
        Calendar.current.startOfDay(for: initialStartDate ?? Date())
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
        cell.configureCell(with: habit, index: indexPath.row)
        
        let isRunning = HabitDataModel.shared.getUserAddedHabits().contains { userHabit in
            userHabit.title == habit.title && userHabit.assignedDates.contains { Calendar.current.startOfDay(for: $0) >= Calendar.current.startOfDay(for: Date()) }
        }
        
        cell.contentView.alpha = isRunning ? 0.5 : 1.0
        
        cell.onInfoTapped = { [weak self] in
            self?.showHabitDetails(habit, index: indexPath.item)
        }
        
        let isSelected = selectedHabits.contains(where: { $0.id == habit.id })
        cell.setSelectionState(isSelected: isSelected)
        cell.contentView.layer.borderWidth = 0
        cell.contentView.layer.borderColor = nil
        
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
            top: 4,
            leading: 0,
            bottom: 4,
            trailing: 0
        )

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(108)
        )

        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: groupSize,
            subitems: [item]
        )

        let section = NSCollectionLayoutSection(group: group)

        // Space between cards
        section.interGroupSpacing = 4
        
        // Space from screen edges
        section.contentInsets = NSDirectionalEdgeInsets(
            top: 16,
            leading: 24,
            bottom: 240, // Extra space for bottom view
            trailing: 24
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
        
        let isRunning = HabitDataModel.shared.getUserAddedHabits().contains { userHabit in
            userHabit.title == habit.title && userHabit.assignedDates.contains { Calendar.current.startOfDay(for: $0) >= Calendar.current.startOfDay(for: Date()) }
        }
        
        if isRunning {
            let alert = UIAlertController(title: "Already Active", message: "This habit is already running. Do you want to change its duration?", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Change Duration", style: .default, handler: { [weak self] _ in
                self?.presentUpdateFrequencySheet(for: habit)
            }))
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            present(alert, animated: true)
        } else {
            toggleSelection(for: habit)
        }
    }
    
    private func showHabitDetails(_ habit: HabitList, index: Int) {
        performSegue(withIdentifier: "habit_list_to_description", sender: ["habit": habit, "index": index])
    }
    
    private func presentUpdateFrequencySheet(for habit: HabitList) {
        let vc = FrequencySelectionViewController()
        vc.selectedHabits = [habit]
        vc.isUpdatingExisting = true
        vc.startDate = scheduleStartDate
        vc.onSuccess = { [weak self] in
            guard let self = self else { return }
            self.habitsCollectionView.reloadData()
        }
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }
    
    private func toggleSelection(for habit: HabitList) {
        if let index = selectedHabits.firstIndex(where: { $0.id == habit.id }) {
            selectedHabits.remove(at: index)
        } else {
            selectedHabits.append(habit)
        }
        habitsCollectionView.reloadData()
        updateBottomSelectionView()
    }


    // MARK: - Bottom Selection View
    
    private func setupBottomSelectionView() {
        bottomSelectionView = UIView()
        bottomSelectionView.backgroundColor = AppTheme.cardBackground
        bottomSelectionView.layer.cornerRadius = 24
        bottomSelectionView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        bottomSelectionView.layer.shadowColor = UIColor.black.cgColor
        bottomSelectionView.layer.shadowOpacity = 0.1
        bottomSelectionView.layer.shadowOffset = CGSize(width: 0, height: -4)
        bottomSelectionView.layer.shadowRadius = 12
        bottomSelectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomSelectionView)
        
        selectedCountLabel = UILabel()
        selectedCountLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        selectedCountLabel.textColor = .label
        selectedCountLabel.translatesAutoresizingMaskIntoConstraints = false
        bottomSelectionView.addSubview(selectedCountLabel)
        
        let clearButton = UIButton(type: .system)
        clearButton.setTitle("Clear All", for: .normal)
        clearButton.tintColor = AppTheme.darkGreen
        clearButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.addTarget(self, action: #selector(clearSelection), for: .touchUpInside)
        bottomSelectionView.addSubview(clearButton)
        
        stackContainer = UIScrollView()
        stackContainer.showsVerticalScrollIndicator = false
        stackContainer.translatesAutoresizingMaskIntoConstraints = false
        stackContainer.delegate = self
        bottomSelectionView.addSubview(stackContainer)
        
        let swipeUpGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleStackSwipeUp))
        swipeUpGesture.direction = .up
        stackContainer.addGestureRecognizer(swipeUpGesture)
        
        setFrequencyButton = UIButton(type: .system)
        setFrequencyButton.backgroundColor = AppTheme.darkGreen
        setFrequencyButton.setTitleColor(.white, for: .normal)
        setFrequencyButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        setFrequencyButton.layer.cornerRadius = 12
        setFrequencyButton.translatesAutoresizingMaskIntoConstraints = false
        setFrequencyButton.addTarget(self, action: #selector(showFrequencySheet), for: .touchUpInside)
        
        let calendarImage = UIImage(systemName: "calendar")
        setFrequencyButton.setImage(calendarImage, for: .normal)
        setFrequencyButton.tintColor = .white
        setFrequencyButton.configuration?.imagePadding = 10
        
        let arrowIcon = UIImageView(image: UIImage(systemName: "arrow.right"))
        arrowIcon.tintColor = .white
        arrowIcon.translatesAutoresizingMaskIntoConstraints = false
        setFrequencyButton.addSubview(arrowIcon)
        
        bottomSelectionView.addSubview(setFrequencyButton)
        
        bottomViewBottomConstraint = bottomSelectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 400)
        stackHeightConstraint = stackContainer.heightAnchor.constraint(equalToConstant: 110)
        
        NSLayoutConstraint.activate([
            stackHeightConstraint,
            arrowIcon.centerYAnchor.constraint(equalTo: setFrequencyButton.centerYAnchor),
            arrowIcon.trailingAnchor.constraint(equalTo: setFrequencyButton.trailingAnchor, constant: -16),
            arrowIcon.widthAnchor.constraint(equalToConstant: 20),
            arrowIcon.heightAnchor.constraint(equalToConstant: 20),
            bottomSelectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomSelectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomViewBottomConstraint,
            
            selectedCountLabel.topAnchor.constraint(equalTo: bottomSelectionView.topAnchor, constant: 20),
            selectedCountLabel.leadingAnchor.constraint(equalTo: bottomSelectionView.leadingAnchor, constant: 24),
            
            clearButton.centerYAnchor.constraint(equalTo: selectedCountLabel.centerYAnchor),
            clearButton.trailingAnchor.constraint(equalTo: bottomSelectionView.trailingAnchor, constant: -24),
            
            stackContainer.topAnchor.constraint(equalTo: selectedCountLabel.bottomAnchor, constant: 16),
            stackContainer.leadingAnchor.constraint(equalTo: bottomSelectionView.leadingAnchor, constant: 24),
            stackContainer.trailingAnchor.constraint(equalTo: bottomSelectionView.trailingAnchor, constant: -24),
            
            setFrequencyButton.topAnchor.constraint(equalTo: stackContainer.bottomAnchor, constant: 16),
            setFrequencyButton.leadingAnchor.constraint(equalTo: bottomSelectionView.leadingAnchor, constant: 24),
            setFrequencyButton.trailingAnchor.constraint(equalTo: bottomSelectionView.trailingAnchor, constant: -24),
            setFrequencyButton.heightAnchor.constraint(equalToConstant: 54),
            setFrequencyButton.bottomAnchor.constraint(equalTo: bottomSelectionView.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    @objc private func clearSelection() {
        selectedHabits.removeAll()
        habitsCollectionView.reloadData()
        updateBottomSelectionView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let phase = selectedPhase {
            filteredHabits = dataModel.getHabits(for: phase)
        }
        habitsCollectionView.reloadData() // Refresh to dim any newly running habits
    }
    
    @objc private func handleStackSwipeUp() {
        if selectedHabits.count <= 1 { return }
        if !isStackExpanded {
            isStackExpanded = true
            animateStackExpansion()
        }
    }
    
    private func animateStackExpansion() {
        UIView.transition(with: stackContainer, duration: 0.3, options: .transitionCrossDissolve, animations: {
            self.renderStackedCards()
        }, completion: nil)
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func updateBottomSelectionView() {
        let count = selectedHabits.count
        
        if count <= 1 && isStackExpanded {
            isStackExpanded = false
        }
        
        if count == 0 {
            UIView.animate(withDuration: 0.3) {
                self.bottomViewBottomConstraint.constant = 400
                self.view.layoutIfNeeded()
            }
            return
        }
        
        let countText = NSMutableAttributedString(string: "\(count)", attributes: [.foregroundColor: AppTheme.darkGreen, .font: UIFont.systemFont(ofSize: 18, weight: .bold)])
        countText.append(NSAttributedString(string: " habits selected\n", attributes: [.foregroundColor: UIColor.label, .font: UIFont.systemFont(ofSize: 16, weight: .semibold)]))
        countText.append(NSAttributedString(string: "Let's set a routine for these", attributes: [.foregroundColor: UIColor.secondaryLabel, .font: UIFont.systemFont(ofSize: 12, weight: .regular)]))
        selectedCountLabel.numberOfLines = 2
        selectedCountLabel.attributedText = countText
        
        setFrequencyButton.setTitle("Set Duration for \(count) Habits", for: .normal)
        
        renderStackedCards()
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
            self.bottomViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
    }
    
    private func renderStackedCards() {
        stackContainer.subviews.forEach { $0.removeFromSuperview() }
        
        let displayCount = isStackExpanded ? selectedHabits.count : min(selectedHabits.count, 3)
        let habitsToDisplay = isStackExpanded ? Array(selectedHabits.reversed()) : Array(selectedHabits.suffix(displayCount).reversed())
        
        stackContainer.isScrollEnabled = isStackExpanded
        
        if isStackExpanded {
            let itemHeight: CGFloat = 68 // 60 + 8 spacing
            let totalHeight = CGFloat(selectedHabits.count) * itemHeight - 8
            stackHeightConstraint.constant = min(totalHeight, 240)
        } else {
            stackHeightConstraint.constant = 110
        }
        
        var previousBottomAnchor: NSLayoutYAxisAnchor? = nil
        
        for (i, habit) in habitsToDisplay.enumerated() {
            let cardView = UIView()
            
            // Try to find the original index in filteredHabits to keep color consistent
            let originalIndex = filteredHabits.firstIndex(where: { $0.id == habit.id }) ?? i
            
            // Get theme colors based on index
            let themes = [
                (bg: UIColor(hex: "#F5EEFE"), iconBg: UIColor(hex: "#EAD7FD"), iconTint: UIColor(hex: "#8B3DFF")),
                (bg: UIColor(hex: "#FFF4E5"), iconBg: UIColor(hex: "#FFE4C4"), iconTint: UIColor(hex: "#FF8C00")),
                (bg: UIColor(hex: "#E8F8F5"), iconBg: UIColor(hex: "#D1F2EB"), iconTint: UIColor(hex: "#1ABC9C")),
                (bg: UIColor(hex: "#FDEDEC"), iconBg: UIColor(hex: "#FADBD8"), iconTint: UIColor(hex: "#E74C3C")),
                (bg: UIColor(hex: "#EBF5FB"), iconBg: UIColor(hex: "#D6EAF8"), iconTint: UIColor(hex: "#3498DB"))
            ]
            let colorIndex = originalIndex % 5
            let theme = themes[colorIndex]
            
            cardView.backgroundColor = theme.bg
            cardView.layer.cornerRadius = 16
            cardView.layer.shadowColor = UIColor.black.cgColor
            cardView.layer.shadowOpacity = 0.05
            cardView.layer.shadowOffset = CGSize(width: 0, height: -2)
            cardView.layer.shadowRadius = 8
            cardView.translatesAutoresizingMaskIntoConstraints = false
            
            let iconBox = UIView()
            iconBox.backgroundColor = .white
            iconBox.layer.cornerRadius = 8
            iconBox.translatesAutoresizingMaskIntoConstraints = false
            cardView.addSubview(iconBox)
            
            let iconImageView = UIImageView(image: UIImage(systemName: habit.icon))
            iconImageView.tintColor = theme.iconTint
            iconImageView.contentMode = .scaleAspectFit
            iconImageView.translatesAutoresizingMaskIntoConstraints = false
            iconBox.addSubview(iconImageView)
            
            let titleLabel = UILabel()
            titleLabel.text = habit.title
            titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            cardView.addSubview(titleLabel)
            
            let removeButton = UIButton(type: .system)
            removeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
            removeButton.tintColor = .secondaryLabel
            removeButton.backgroundColor = .white
            removeButton.layer.cornerRadius = 12
            removeButton.translatesAutoresizingMaskIntoConstraints = false
            removeButton.tag = selectedHabits.firstIndex(where: { $0.id == habit.id }) ?? 0
            removeButton.addTarget(self, action: #selector(removeHabit(_:)), for: .touchUpInside)
            cardView.addSubview(removeButton)
            
            stackContainer.insertSubview(cardView, at: 0)
            
            if isStackExpanded {
                let topAnchor = previousBottomAnchor ?? stackContainer.contentLayoutGuide.topAnchor
                let topConstant: CGFloat = previousBottomAnchor == nil ? 0 : 8
                
                NSLayoutConstraint.activate([
                    cardView.topAnchor.constraint(equalTo: topAnchor, constant: topConstant),
                    cardView.leadingAnchor.constraint(equalTo: stackContainer.frameLayoutGuide.leadingAnchor),
                    cardView.trailingAnchor.constraint(equalTo: stackContainer.frameLayoutGuide.trailingAnchor),
                    cardView.heightAnchor.constraint(equalToConstant: 60)
                ])
                previousBottomAnchor = cardView.bottomAnchor
            } else {
                let topOffset = CGFloat(i) * 22.0
                let sideInset = CGFloat(i) * 16.0
                
                NSLayoutConstraint.activate([
                    cardView.topAnchor.constraint(equalTo: stackContainer.contentLayoutGuide.topAnchor, constant: topOffset),
                    cardView.leadingAnchor.constraint(equalTo: stackContainer.frameLayoutGuide.leadingAnchor, constant: sideInset),
                    cardView.trailingAnchor.constraint(equalTo: stackContainer.frameLayoutGuide.trailingAnchor, constant: -sideInset),
                    cardView.heightAnchor.constraint(equalToConstant: 60)
                ])
                previousBottomAnchor = cardView.bottomAnchor
            }
            
            NSLayoutConstraint.activate([
                iconBox.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
                iconBox.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
                iconBox.widthAnchor.constraint(equalToConstant: 32),
                iconBox.heightAnchor.constraint(equalToConstant: 32),
                
                iconImageView.centerXAnchor.constraint(equalTo: iconBox.centerXAnchor),
                iconImageView.centerYAnchor.constraint(equalTo: iconBox.centerYAnchor),
                iconImageView.widthAnchor.constraint(equalToConstant: 18),
                iconImageView.heightAnchor.constraint(equalToConstant: 18),
                
                titleLabel.leadingAnchor.constraint(equalTo: iconBox.trailingAnchor, constant: 12),
                titleLabel.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
                
                removeButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
                removeButton.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
                removeButton.widthAnchor.constraint(equalToConstant: 24),
                removeButton.heightAnchor.constraint(equalToConstant: 24)
            ])
        }
        
        if isStackExpanded, let lastBottom = previousBottomAnchor {
            lastBottom.constraint(equalTo: stackContainer.contentLayoutGuide.bottomAnchor, constant: 0).isActive = true
        }
    }
    
    @objc private func removeHabit(_ sender: UIButton) {
        let index = sender.tag
        if selectedHabits.indices.contains(index) {
            selectedHabits.remove(at: index)
            habitsCollectionView.reloadData()
            updateBottomSelectionView()
        }
    }
    
    @objc private func showFrequencySheet() {
        let vc = FrequencySelectionViewController()
        vc.selectedHabits = selectedHabits
        vc.startDate = scheduleStartDate
        vc.onSuccess = { [weak self] in
            guard let self = self else { return }
            self.selectedHabits.removeAll()
            self.habitsCollectionView.reloadData()
            self.updateBottomSelectionView()
        }
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "habit_list_to_description",
           let destination = segue.destination as? HabitDescription,
           let dict = sender as? [String: Any],
            let habit = dict["habit"] as? HabitList,
           let index = dict["index"] as? Int {
            destination.habit = habit
            destination.themeIndex = index
            destination.initialStartDate = scheduleStartDate
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView == stackContainer {
            if isStackExpanded && scrollView.contentOffset.y < -40 {
                isStackExpanded = false
                animateStackExpansion()
            }
        }
    }
}
