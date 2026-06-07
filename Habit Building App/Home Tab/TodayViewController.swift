import UIKit

final class TodayViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var parentProfileButton: UIButton!

<<<<<<< HEAD
    private let sectionContentInset: CGFloat = 20
    private let homeTitleContentInset: CGFloat = 36
    private let homeHeaderView = UIView()
    private let homeTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Home"
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.textColor = AppTheme.darkGreen
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

=======
    private let sectionContentInset: CGFloat = 32
>>>>>>> main

    private enum Section: Int, CaseIterable {
        case memories = 0
        case calendar = 1
        case habits = 2
    }

    private var habits: [Habit] = []
    private var selectedDate = Calendar.current.startOfDay(for: Date())
    private var memoryMonths: [MemoryMonthDisplay] = []
    private var expandedHabitIDs = Set<String>()
    private var visibleSections: [Section] {
        var sections: [Section] = []
        sections.append(.memories)
        sections.append(.calendar)
        sections.append(.habits)
        return sections
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Home"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = AppTheme.background
        setupTableView()
        observeMemoryChanges()
        observeHabitChanges()
    }
    
    

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
<<<<<<< HEAD
        navigationItem.title = nil
        navigationItem.largeTitleDisplayMode = .never
        navigationController?.navigationBar.prefersLargeTitles = false
=======
        navigationItem.title = "Home"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        AppTheme.applyNavigationAppearance(
            to: navigationController,
            backgroundColor: AppTheme.background,
            foregroundColor: AppTheme.darkGreen
        )
        setNeedsStatusBarAppearanceUpdate()
        selectedDate = Calendar.current.startOfDay(for: Date())
>>>>>>> main
        loadMemories()
        reloadHabits()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        AppTheme.applyNavigationAppearance(to: navigationController)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkAndShowWeekendRewardAlert()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        AppTheme.applyNavigationAppearance(
            to: navigationController,
            backgroundColor: AppTheme.background,
            foregroundColor: AppTheme.darkGreen
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupTableView() {
        tableView.register(
            MemoriesTableViewCell.self,
            forCellReuseIdentifier: MemoriesTableViewCell.reuseID
        )
        tableView.register(
            EmptyStateTableViewCell.self,
            forCellReuseIdentifier: EmptyStateTableViewCell.reuseID
        )
        tableView.register(
            UINib(nibName: "InlineCalendarTableViewCell", bundle: nil),
            forCellReuseIdentifier: "InlineCalendarTableViewCell"
        )
        tableView.register(
            UINib(nibName: "HabitTableViewCell", bundle: nil),
            forCellReuseIdentifier: "HabitTableViewCell"
        )

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 74
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 100, right: 0)
        tableView.backgroundColor = AppTheme.background
        tableView.separatorStyle = .none
<<<<<<< HEAD
        configureHomeHeader()
    }

    private func configureHomeHeader() {
        homeHeaderView.backgroundColor = .clear
        homeHeaderView.addSubview(homeTitleLabel)

        NSLayoutConstraint.activate([
            homeTitleLabel.leadingAnchor.constraint(equalTo: homeHeaderView.leadingAnchor, constant: homeTitleContentInset),
            homeTitleLabel.trailingAnchor.constraint(equalTo: homeHeaderView.trailingAnchor, constant: -homeTitleContentInset),
            homeTitleLabel.topAnchor.constraint(equalTo: homeHeaderView.topAnchor, constant: 6),
            homeTitleLabel.bottomAnchor.constraint(equalTo: homeHeaderView.bottomAnchor, constant: -8)
        ])

        tableView.tableHeaderView = homeHeaderView
        updateHomeHeader()
    }

    private func updateHomeHeader() {
        guard tableView.tableHeaderView === homeHeaderView else { return }
        let targetWidth = tableView.bounds.width
        guard targetWidth > 0 else { return }

        let size = homeHeaderView.systemLayoutSizeFitting(
            CGSize(width: targetWidth, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        if homeHeaderView.frame.width != targetWidth || homeHeaderView.frame.height != size.height {
            homeHeaderView.frame = CGRect(x: 0, y: 0, width: targetWidth, height: size.height)
            tableView.tableHeaderView = homeHeaderView
        }
=======
>>>>>>> main
    }

    private func observeMemoryChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(memoryAdded),
            name: .memoryAdded,
            object: nil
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


    @IBAction private func addButtonTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Temp", bundle: nil)
        guard
            let habitPhaseVC = storyboard.instantiateViewController(
                withIdentifier: "Add"
            ) as? HabitPhaseViewController
        else {
            return
        }

        habitPhaseVC.initialStartDate = selectedDate
        navigationController?.pushViewController(habitPhaseVC, animated: true)
    }

    @IBAction private func parentProfileTapped(_ sender: UIButton) {
        openProfileScreen()
    }

    @IBAction private func parentProfileBarButtonTapped(_ sender: UIBarButtonItem) {
        openProfileScreen()
    }

    private func openProfileScreen() {
        guard let profile = DatabaseManager.shared.currentUserProfile() else {
            let alert = UIAlertController(
                title: "Profile Unavailable",
                message: "Sign in again to load your profile details.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let profileVC = storyboard.instantiateViewController(withIdentifier: "ProfileViewController") as? ProfileViewController {
            profileVC.profile = profile
            navigationController?.pushViewController(profileVC, animated: true)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let profileVC = segue.destination as? ProfileViewController {
            profileVC.profile = DatabaseManager.shared.currentUserProfile()
        }
    }

    @objc private func memoryAdded() {
        loadMemories()
    }

    @objc private func habitDataChanged() {
        habits = HabitDataModel.shared.getHabits(for: selectedDate)
        tableView.reloadData()
    }

    @objc private func templatesButtonTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard
            let navVC = storyboard.instantiateViewController(withIdentifier: "TemplatesNavVC")
                as? UINavigationController
        else {
            return
        }

        if let templateVC = navVC.viewControllers.first as? TemplateViewController {
            templateVC.renderStartDate = selectedDate
        }

        navVC.modalPresentationStyle = .pageSheet
        present(navVC, animated: true)
    }

    private func loadMemories() {
        memoryMonths = MemoriesManager.shared.fetchMonthlyHighlights()
        tableView.reloadData()
    }

    private func reloadHabits() {
        habits = HabitDataModel.shared.getHabits(for: selectedDate)
        tableView.reloadData()
    }

    private func showMonth(_ month: MemoryMonthDisplay) {
        let vc = MonthMemoriesViewController(monthStart: month.monthStart)
        navigationController?.pushViewController(vc, animated: true)
    }

    private func showDayMemories(for date: Date) {
        let vc = DayMemoriesViewController(date: date)
        navigationController?.pushViewController(vc, animated: true)
    }

    private func showJournalCalendar(startingAt date: Date) {
        let vc = JournalCalendarViewController(initialDate: date)
        vc.onDateChanged = { [weak self] date in
            self?.selectedDate = date
            self?.reloadHabits()
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    private func showAllMemories() {
        navigationController?.pushViewController(AllMemoriesViewController(), animated: true)
    }

    private func presentCustomCamera() {
        let cameraVC = CustomCameraViewController(nibName: "CustomCameraViewController", bundle: nil)
        cameraVC.modalPresentationStyle = .fullScreen
        present(cameraVC, animated: true)
    }

    private func showApprovalPopup(for habit: Habit) {
        let alert = UIAlertController(
            title: "Review Habit",
            message: "Approve or reject \(habit.title) for \(formattedSelectedDate()).",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Approve", style: .default) { [weak self] _ in
            self?.updateHabit(habit, to: .approved)
        })

        alert.addAction(UIAlertAction(title: "Reject", style: .destructive) { [weak self] _ in
            self?.updateHabit(habit, to: .rejected)
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func updateHabit(_ habit: Habit, to status: HabitStatus) {
        HabitDataModel.shared.updateHabitStatus(
            habitId: habit.habitId,
            status: status,
            for: selectedDate
        )

        switch status {
        case .approved:
            HabitStore.shared.parentApproved(habitId: habit.habitId, for: selectedDate)
        case .rejected:
            HabitStore.shared.parentRejected(habitId: habit.habitId, for: selectedDate)
        case .notDone, .pendingApproval:
            HabitStore.shared.onHabitsUpdated?()
        }

        reloadHabits()
    }

    private func updateDayStatus(for habit: Habit, date: Date, status: HabitStatus) {
        HabitDataModel.shared.updateHabitStatus(
            habitId: habit.habitId,
            status: status,
            for: date
        )

        switch status {
        case .approved:
            HabitStore.shared.parentApproved(habitId: habit.habitId, for: date)
        case .rejected:
            HabitStore.shared.parentRejected(habitId: habit.habitId, for: date)
        case .notDone, .pendingApproval:
            HabitStore.shared.onHabitsUpdated?()
        }
    }

    private func confirmDeleteHabit(_ habit: Habit, completion: @escaping () -> Void) {
        let alert = UIAlertController(
            title: "Delete Habit?",
            message: "This will remove \(habit.title) from its assigned days. You can assign it again after deleting it.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            completion()
        })

        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            HabitDataModel.shared.removeUserHabit(habitId: habit.habitId)
            HabitStore.shared.removeHabit(habitId: habit.habitId)
            self?.reloadHabits()
            completion()
        })

        present(alert, animated: true)
    }

    private func habitsHeaderTitle() -> String {
        let calendar = Calendar.current

        if calendar.isDateInToday(selectedDate) {
            return "Habit Check"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return "Habits for \(formatter.string(from: selectedDate))"
    }

    private func formattedSelectedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: selectedDate)
    }

    private func checkAndShowWeekendRewardAlert() {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        guard weekday == 1 || weekday == 7 else { return }

        let todayKey = Habit.dateKey(for: Date())
        let storageKey = "habitHarmony.weekendRewardAlertShownDate"
        guard UserDefaults.standard.string(forKey: storageKey) != todayKey else { return }

        let alert = UIAlertController(
            title: "Weekend Reward!",
            message: "It's the weekend! Don't forget to give your child a small reward or plan a fun activity to celebrate their consistency this week.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Got it!", style: .default) { _ in
            UserDefaults.standard.set(todayKey, forKey: storageKey)
        })
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.present(alert, animated: true)
        }
    }
}

extension TodayViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        visibleSections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard section < visibleSections.count else { return 0 }

        switch visibleSections[section] {
        case .memories:
            return 1
        case .calendar:
            return 1
        case .habits:
            return habits.isEmpty ? 1 : habits.count
        }
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard indexPath.section < visibleSections.count else {
            return UITableViewCell()
        }

        switch visibleSections[indexPath.section] {
        case .memories:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: MemoriesTableViewCell.reuseID,
                for: indexPath
            ) as! MemoriesTableViewCell

            cell.configure(with: memoryMonths, selectedDate: selectedDate)
            cell.onMonthSelected = { [weak self] month in
                self?.showMonth(month)
            }
            cell.onMemorySelected = { [weak self] memory in
                self?.navigationController?.pushViewController(
                    MemoryPreviewViewController(memory: memory),
                    animated: true
                )
            }
            cell.onDaySelected = { [weak self] date in
                self?.showDayMemories(for: date)
            }
            cell.onAddPhotoSelected = { [weak self] in
                self?.presentCustomCamera()
            }
            cell.onViewAllSelected = { [weak self] in
                self?.showAllMemories()
            }
            return cell

        case .calendar:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "InlineCalendarTableViewCell",
                for: indexPath
            ) as! InlineCalendarTableViewCell

            cell.configure(
                selectedDate: selectedDate,
                scheduledDates: HabitDataModel.shared.allAssignedDates()
            )
            cell.onDateSelected = { [weak self] date in
                self?.selectedDate = date
                self?.reloadHabits()
                self?.showJournalCalendar(startingAt: date)
            }
            return cell

        case .habits:
            if habits.isEmpty {
                return tableView.dequeueReusableCell(
                    withIdentifier: EmptyStateTableViewCell.reuseID,
                    for: indexPath
                ) as! EmptyStateTableViewCell
            }

            let cell = tableView.dequeueReusableCell(
                withIdentifier: "HabitTableViewCell",
                for: indexPath
            ) as! HabitTableViewCell
            let habit = habits[indexPath.row]
            cell.configure(
                with: habit,
                isExpanded: expandedHabitIDs.contains(habit.habitId),
                dayStates: HabitDataModel.shared.dayStates(for: habit.habitId)
            )
            cell.onDayStatusChanged = { [weak self] date, status in
                self?.updateDayStatus(for: habit, date: date, status: status)
            }
            return cell
        }
    }
}

extension TodayViewController: UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        guard indexPath.section < visibleSections.count else { return 0 }

        switch visibleSections[indexPath.section] {
        case .memories:
            return UITableView.automaticDimension
        case .calendar:
            return 155
        case .habits:
            return UITableView.automaticDimension
        }
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard indexPath.section < visibleSections.count,
              visibleSections[indexPath.section] == .habits,
              !habits.isEmpty else {
            return nil
        }

        let habit = habits[indexPath.row]
        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { [weak self] _, _, completion in
            self?.confirmDeleteHabit(habit) {
                completion(true)
            }
        }

        deleteAction.image = UIImage(systemName: "trash")

        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        configuration.performsFirstActionWithFullSwipe = false
        return configuration
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard section < visibleSections.count,
              visibleSections[section] == .habits else {
            return nil
        }

        let header = UIView()
        header.backgroundColor = .clear

        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.text = habitsHeaderTitle()
        label.textColor = AppTheme.darkGreen
        label.translatesAutoresizingMaskIntoConstraints = false

        let templatesButton = UIButton(type: .system)
        templatesButton.setImage(UIImage(systemName: "photo.on.rectangle.angled"), for: .normal)
        templatesButton.tintColor = AppTheme.darkGreen
        templatesButton.translatesAutoresizingMaskIntoConstraints = false
        templatesButton.addTarget(self, action: #selector(templatesButtonTapped), for: .touchUpInside)

        header.addSubview(label)
        header.addSubview(templatesButton)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: sectionContentInset),
            label.centerYAnchor.constraint(equalTo: header.centerYAnchor),

            templatesButton.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -sectionContentInset),
            templatesButton.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            templatesButton.widthAnchor.constraint(equalToConstant: 30),
            templatesButton.heightAnchor.constraint(equalToConstant: 30)
        ])

        return header
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        guard section < visibleSections.count,
              visibleSections[section] == .habits else {
            return 0
        }

        return 50
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.section < visibleSections.count,
              visibleSections[indexPath.section] == .habits,
              !habits.isEmpty else {
            return
        }

        let habit = habits[indexPath.row]
        if expandedHabitIDs.contains(habit.habitId) {
            expandedHabitIDs.remove(habit.habitId)
        } else {
            expandedHabitIDs.insert(habit.habitId)
        }

        guard let cell = tableView.cellForRow(at: indexPath) as? HabitTableViewCell else {
            tableView.reloadRows(at: [indexPath], with: .automatic)
            return
        }

        let isExpanded = expandedHabitIDs.contains(habit.habitId)
        cell.setExpanded(isExpanded, animated: true)
        UIView.animate(
            withDuration: 0.55,
            delay: 0,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.4,
            options: [.curveEaseInOut, .allowUserInteraction],
            animations: {
                tableView.beginUpdates()
                tableView.endUpdates()
            }
        )
    }
}

private struct AllMemorySection {
    let monthStart: Date
    let title: String
    let memories: [MemoryCardDisplay]
}

final class AllMemoriesViewController: UIViewController {

    private var sections: [AllMemorySection] = []

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 4
        layout.minimumInteritemSpacing = 4
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 26, right: 16)
        layout.headerReferenceSize = CGSize(width: 1, height: 46)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = AppTheme.background
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(AllMemoryPhotoCell.self, forCellWithReuseIdentifier: AllMemoryPhotoCell.reuseID)
        collectionView.register(
            AllMemorySectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: AllMemorySectionHeaderView.reuseID
        )
        return collectionView
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "No memories yet"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "All Memories"
        view.backgroundColor = AppTheme.background
        setupUI()
        reloadMemories()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadMemories()
    }

    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func reloadMemories() {
        let memories = MemoriesManager.shared.fetchMemoryCards()
        let grouped = Dictionary(grouping: memories) { memory in
            Self.monthStart(for: memory.date)
        }

        sections = grouped
            .map { monthStart, memories in
                AllMemorySection(
                    monthStart: monthStart,
                    title: MemoriesManager.shared.monthTitle(for: monthStart),
                    memories: memories.sorted { $0.date > $1.date }
                )
            }
            .sorted { $0.monthStart > $1.monthStart }

        emptyLabel.isHidden = !sections.isEmpty
        collectionView.reloadData()
    }

    private static func monthStart(for date: Date) -> Date {
        let components = Calendar.current.dateComponents([.year, .month], from: date)
        return Calendar.current.date(from: components) ?? date
    }
}

extension AllMemoriesViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        sections.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        sections[section].memories.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: AllMemoryPhotoCell.reuseID,
            for: indexPath
        ) as! AllMemoryPhotoCell
        cell.configure(with: sections[indexPath.section].memories[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let memory = sections[indexPath.section].memories[indexPath.item]
        navigationController?.pushViewController(MemoryPreviewViewController(memory: memory), animated: true)
    }

    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }

        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: AllMemorySectionHeaderView.reuseID,
            for: indexPath
        ) as! AllMemorySectionHeaderView
        header.configure(title: sections[indexPath.section].title)
        return header
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns: CGFloat = 3
        let spacing: CGFloat = 4
        let horizontalInsets: CGFloat = 32
        let availableWidth = collectionView.bounds.width - horizontalInsets - spacing * (columns - 1)
        let width = floor(availableWidth / columns)
        return CGSize(width: width, height: width)
    }
}

final class AllMemoryPhotoCell: UICollectionViewCell {
    static let reuseID = "AllMemoryPhotoCell"

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = AppTheme.softGreenBackground
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
    }

    private func setupUI() {
        contentView.clipsToBounds = true
        contentView.layer.cornerRadius = 6
        contentView.addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    func configure(with memory: MemoryCardDisplay) {
        imageView.image = memory.image
        accessibilityLabel = "\(memory.title), \(DateFormatter.localizedString(from: memory.date, dateStyle: .medium, timeStyle: .none))"
    }
}

final class AllMemorySectionHeaderView: UICollectionReusableView {
    static let reuseID = "AllMemorySectionHeaderView"

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = AppTheme.darkGreen
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }

    func configure(title: String) {
        titleLabel.text = title
    }
}

final class DayMemoriesViewController: UIViewController {

    private let date: Date
    private var memories: [MemoryCardDisplay] = []

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 14
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = AppTheme.background
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(MonthMemoryCell.self, forCellWithReuseIdentifier: MonthMemoryCell.reuseID)
        return collectionView
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "No memories for this day"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()

    init(date: Date) {
        self.date = Calendar.current.startOfDay(for: date)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        title = titleText()
        setupUI()
        reloadMemories()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadMemories()
    }

    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func reloadMemories() {
        memories = MemoriesManager.shared.fetchMemories(on: date)
        emptyLabel.isHidden = !memories.isEmpty
        collectionView.reloadData()
    }

    private func titleText() -> String {
        if Calendar.current.isDateInToday(date) {
            return "Today's Memories"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

extension DayMemoriesViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        memories.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MonthMemoryCell.reuseID,
            for: indexPath
        ) as! MonthMemoryCell
        cell.configure(with: memories[indexPath.item], isPicked: false)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let previewVC = MemoryPreviewViewController(memory: memories[indexPath.item])
        navigationController?.pushViewController(previewVC, animated: true)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = (collectionView.bounds.width - 44) / 2
        return CGSize(width: width, height: width * 1.42)
    }
}

final class MonthMemoriesViewController: UIViewController {

    private let monthStart: Date
    private var memories: [MemoryCardDisplay] = []
    private var isSelectionModeActive = false {
        didSet {
            updateSelectionUI()
        }
    }

    private var selectedMemoryIDs = Set<UUID>() {
        didSet {
            updateSelectionUI()
        }
    }

    private lazy var collageButtonItem = UIBarButtonItem(
        image: UIImage(systemName: "rectangle.3.group"),
        style: .plain,
        target: self,
        action: #selector(templateTapped)
    )

    private lazy var selectButtonItem = UIBarButtonItem(
        title: "Select",
        style: .plain,
        target: self,
        action: #selector(selectTapped)
    )

    private lazy var selectAllButtonItem = UIBarButtonItem(
        title: "Select All",
        style: .plain,
        target: self,
        action: #selector(selectAllTapped)
    )

    private lazy var cancelSelectionButtonItem = UIBarButtonItem(
        title: "Cancel",
        style: .plain,
        target: self,
        action: #selector(cancelSelectionTapped)
    )

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 14
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 88, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = AppTheme.background
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(MonthMemoryCell.self, forCellWithReuseIdentifier: MonthMemoryCell.reuseID)
        return collectionView
    }()

    private let deleteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "trash"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 26
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isHidden = true
        return button
    }()

    init(monthStart: Date) {
        self.monthStart = monthStart
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        navigationItem.rightBarButtonItem = selectButtonItem
        setupUI()
        reloadMemories()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadMemories()
    }

    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(deleteButton)

        deleteButton.addTarget(self, action: #selector(deleteSelectedTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            deleteButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            deleteButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            deleteButton.widthAnchor.constraint(equalToConstant: 52),
            deleteButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    private func reloadMemories() {
        memories = MemoriesManager.shared.fetchMemories(inMonth: monthStart)
        title = MemoriesManager.shared.monthTitle(for: monthStart)
        isSelectionModeActive = false
        selectedMemoryIDs.removeAll()
        collectionView.reloadData()

        if memories.isEmpty, navigationController?.topViewController == self {
            navigationController?.popViewController(animated: true)
        }
    }

    @objc private func templateTapped() {
        guard !memories.isEmpty else { return }

        let selectedMemories = memories.filter { selectedMemoryIDs.contains($0.id) }
        guard !selectedMemories.isEmpty else {
            showSelectionAlert()
            return
        }

        let storyboard = UIStoryboard(name: "ScrapbookScreens", bundle: nil)
        guard let navVC = storyboard.instantiateInitialViewController() as? UINavigationController,
              let pickerVC = navVC.viewControllers.first as? TemplatePickerViewController else {
            return
        }

        pickerVC.sourceImages = selectedMemories.map(\.image)
        pickerVC.collageTitle = "\(MemoriesManager.shared.monthTitle(for: monthStart)) Collage"
        navigationController?.pushViewController(pickerVC, animated: true)
    }

    @objc private func selectTapped() {
        isSelectionModeActive = true
    }

    @objc private func selectAllTapped() {
        isSelectionModeActive = true
        selectedMemoryIDs = Set(memories.map(\.id))
    }

    @objc private func cancelSelectionTapped() {
        isSelectionModeActive = false
        selectedMemoryIDs.removeAll()
    }

    @objc private func deleteSelectedTapped() {
        let selected = memories.filter { selectedMemoryIDs.contains($0.id) }
        guard !selected.isEmpty else { return }

        let alert = UIAlertController(
            title: "Delete Selected Photos?",
            message: "This will remove the selected photos from this month.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            selected.forEach { MemoriesManager.shared.deleteMemory(id: $0.id) }
            self?.reloadMemories()
        })
        present(alert, animated: true)
    }

    private func toggleSelection(for memory: MemoryCardDisplay) {
        isSelectionModeActive = true

        if selectedMemoryIDs.contains(memory.id) {
            selectedMemoryIDs.remove(memory.id)
        } else {
            selectedMemoryIDs.insert(memory.id)
        }
    }

    private func updateSelectionUI() {
        let selectedCount = selectedMemoryIDs.count
        let isSelecting = isSelectionModeActive

        deleteButton.isHidden = selectedCount == 0
        deleteButton.isEnabled = selectedCount > 0
        deleteButton.alpha = selectedCount > 0 ? 1 : 0.45
        collageButtonItem.isEnabled = selectedCount > 0
        navigationItem.leftBarButtonItem = isSelecting ? cancelSelectionButtonItem : nil
        navigationItem.rightBarButtonItems = isSelecting
            ? rightItemsForActiveSelection()
            : [selectButtonItem]

        title = isSelecting
            ? "\(selectedCount) Selected"
            : MemoriesManager.shared.monthTitle(for: monthStart)

        collectionView.reloadData()
    }

    private func rightItemsForActiveSelection() -> [UIBarButtonItem] {
        selectedMemoryIDs.count == memories.count
            ? [collageButtonItem]
            : [collageButtonItem, selectAllButtonItem]
    }

    private func showSelectionAlert() {
        let alert = UIAlertController(
            title: "Select Photos",
            message: "Long press a photo first, then tap more photos or use Select All.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension MonthMemoriesViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        memories.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MonthMemoryCell.reuseID,
            for: indexPath
        ) as! MonthMemoryCell

        let memory = memories[indexPath.item]
        cell.configure(with: memory, isPicked: selectedMemoryIDs.contains(memory.id))
        cell.onLongPress = { [weak self] in
            self?.toggleSelection(for: memory)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let memory = memories[indexPath.item]
        if isSelectionModeActive {
            toggleSelection(for: memory)
            return
        }

        let previewVC = MemoryPreviewViewController(memory: memory)
        navigationController?.pushViewController(previewVC, animated: true)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = (collectionView.bounds.width - 44) / 2
        return CGSize(width: width, height: width * 1.42)
    }
}

final class MonthMemoryCell: UICollectionViewCell {

    static let reuseID = "MonthMemoryCell"

    var onLongPress: (() -> Void)?

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 20
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.72).cgColor
        ]
        gradient.locations = [0.3, 1.0]
        return gradient
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .white
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        label.textColor = UIColor.white.withAlphaComponent(0.88)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.82)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let selectionBadge: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = AppTheme.darkGreen
        imageView.backgroundColor = .white
        imageView.layer.cornerRadius = 14
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.isHidden = true
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = imageView.bounds
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onLongPress = nil
    }

    private func setupUI() {
        contentView.backgroundColor = .clear
        contentView.addSubview(imageView)
        imageView.layer.addSublayer(gradientLayer)
        imageView.addSubview(titleLabel)
        imageView.addSubview(descriptionLabel)
        imageView.addSubview(dateLabel)
        imageView.addSubview(selectionBadge)

        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        contentView.addGestureRecognizer(longPress)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            selectionBadge.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 10),
            selectionBadge.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 10),
            selectionBadge.widthAnchor.constraint(equalToConstant: 28),
            selectionBadge.heightAnchor.constraint(equalToConstant: 28),

            titleLabel.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: descriptionLabel.topAnchor, constant: -4),

            descriptionLabel.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
            descriptionLabel.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
            descriptionLabel.bottomAnchor.constraint(equalTo: dateLabel.topAnchor, constant: -4),

            dateLabel.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
            dateLabel.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
            dateLabel.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with memory: MemoryCardDisplay, isPicked: Bool) {
        imageView.image = memory.image
        titleLabel.text = memory.title
        descriptionLabel.text = memory.details.isEmpty ? memory.tag : memory.details

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        dateLabel.text = formatter.string(from: memory.date)

        imageView.layer.borderWidth = isPicked ? 3 : 0
        imageView.layer.borderColor = AppTheme.darkGreen.cgColor
        selectionBadge.isHidden = !isPicked
        selectionBadge.image = UIImage(systemName: "checkmark.circle.fill")
    }

    @objc private func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
        guard recognizer.state == .began else { return }
        onLongPress?()
    }
}
