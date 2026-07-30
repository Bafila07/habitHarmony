import UIKit

private struct HabitProgressSection {
    let title: String?
    let habits: [HabitProgressDetail]
}

final class AllHabitsViewController: UIViewController {

    private let collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewFlowLayout()
    )

    private let progressManager = ProgressManager.shared
    private let dataModel = HabitDataModel.shared
    private var sections: [HabitProgressSection] = []
    private var filter: ProgressHabitFilter = .all
    private var screenTitleOverride: String?

    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let percentLabel = UILabel()
    private let emptyLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = AppTheme.background
        title = screenTitleOverride ?? filter.title

        setupHeader()
        setupCollectionView()
        setupEmptyState()
        observeHabitChanges()
        reloadHabits()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadHabits()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }

    func configure(filter: ProgressHabitFilter, title: String? = nil) {
        self.filter = filter
        screenTitleOverride = title
    }

    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = AppTheme.cardBackground
        headerView.layer.cornerRadius = 20
        headerView.layer.cornerCurve = .continuous
        headerView.layer.borderWidth = 1
        headerView.layer.borderColor = AppTheme.cardBorder.cgColor
        view.addSubview(headerView)

        titleLabel.text = screenTitleOverride ?? filter.title
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen

        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.numberOfLines = 2

        percentLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 30, weight: .heavy)
        percentLabel.textColor = AppTheme.primaryGreen
        percentLabel.textAlignment = .right
        percentLabel.adjustsFontSizeToFitWidth = true
        percentLabel.minimumScaleFactor = 0.72
        percentLabel.setContentHuggingPriority(.required, for: .horizontal)

        [titleLabel, subtitleLabel, percentLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            headerView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: percentLabel.leadingAnchor, constant: -12),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: percentLabel.leadingAnchor, constant: -12),
            subtitleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16),

            percentLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            percentLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            percentLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 82)
        ])
    }

    private func updateHeader() {
        let displayedHabits = sections.flatMap(\.habits)
        let elapsedDays = displayedHabits.reduce(0) { $0 + $1.elapsedDays }
        let completedDays = displayedHabits.reduce(0) { $0 + $1.completedDays }
        let bestStreak = displayedHabits.map(\.bestStreak).max() ?? 0
        let percent = elapsedDays == 0 ? 0 : (Double(completedDays) / Double(elapsedDays)) * 100

        percentLabel.text = "\(Int(percent.rounded()))%"
        percentLabel.textColor = AppTheme.progressColor(for: percent)

        let habitCount = displayedHabits.count
        let activeCount = displayedHabits.filter(\.isActive).count
        let habitText = habitCount == 1 ? "1 habit" : "\(habitCount) habits"
        let activeText = activeCount == 1 ? "1 active" : "\(activeCount) active"
        let completionText = elapsedDays == 0 ? "no elapsed days yet" : "\(completedDays)/\(elapsedDays) completed days"
        subtitleLabel.text = "\(habitText) - \(activeText) - \(completionText) - best streak \(bestStreak)"
    }

    private func setupCollectionView() {
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        collectionView.register(
            HabitRingCell.self,
            forCellWithReuseIdentifier: HabitRingCell.identifier
        )
        collectionView.register(
            HabitProgressSectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: HabitProgressSectionHeaderView.identifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
    }

    private func setupEmptyState() {
        emptyLabel.text = "No habits are active yet. Add a habit to start tracking progress."
        emptyLabel.textColor = AppTheme.mutedText
        emptyLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func observeHabitChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(habitDataChanged),
            name: .habitDataDidChange,
            object: nil
        )
    }

    private func reloadHabits() {
        sections = habitSections(from: progressManager.habitDetails())
        updateHeader()
        emptyLabel.text = filter.emptyMessage
        emptyLabel.isHidden = !sections.flatMap(\.habits).isEmpty
        collectionView.reloadData()
    }

    private func habitSections(from details: [HabitProgressDetail]) -> [HabitProgressSection] {
        let filteredDetails = filteredHabitDetails(details)

        guard case .all = filter else {
            return filteredDetails.isEmpty
                ? []
                : [HabitProgressSection(title: nil, habits: filteredDetails)]
        }

        let ongoing = filteredDetails.filter(\.isActive)
        let completedOrOver = filteredDetails.filter { !$0.isActive }
        var groupedSections: [HabitProgressSection] = []

        if !ongoing.isEmpty {
            groupedSections.append(HabitProgressSection(title: "Ongoing", habits: ongoing))
        }

        if !completedOrOver.isEmpty {
            groupedSections.append(HabitProgressSection(title: "Completed or Over", habits: completedOrOver))
        }

        return groupedSections
    }

    private func filteredHabitDetails(_ details: [HabitProgressDetail]) -> [HabitProgressDetail] {
        switch filter {
        case .all:
            return details
        case .active:
            return details.filter(\.isActive)
        case .needsAttention:
            return details
                .filter { $0.elapsedDays > 0 && $0.completedDays == 0 }
                .sorted { lhs, rhs in
                    if lhs.missedDays == rhs.missedDays {
                        return lhs.habit.title.localizedCaseInsensitiveCompare(rhs.habit.title) == .orderedAscending
                    }
                    return lhs.missedDays > rhs.missedDays
                }
        case .highConsistency:
            return details
                .filter { $0.elapsedDays > 0 && $0.completionPercent >= 80 }
                .sorted { lhs, rhs in
                    if lhs.completionPercent == rhs.completionPercent {
                        return lhs.currentStreak > rhs.currentStreak
                    }
                    return lhs.completionPercent > rhs.completionPercent
                }
        case .focusNext(let trait, let phase, _):
            return details
                .filter { detail in
                    guard detail.isActive,
                          detail.elapsedDays > 0,
                          detail.completionPercent < 80 else {
                        return false
                    }

                    if let trait {
                        return detail.traitWeights.contains { $0.title == trait }
                    }

                    if let phase {
                        return matchesPhase(phase, detail: detail)
                    }

                    return true
                }
                .sorted { lhs, rhs in
                    if lhs.completionPercent == rhs.completionPercent {
                        return lhs.missedDays > rhs.missedDays
                    }
                    return lhs.completionPercent < rhs.completionPercent
                }
        case .phase(let phase, _):
            return details.filter { detail in
                matchesPhase(phase, detail: detail)
            }
        case .trait(let trait):
            return details.filter { detail in
                detail.traitWeights.contains { $0.title == trait }
            }
        }
    }

    private func matchesPhase(_ phase: HabitPhaseType, detail: HabitProgressDetail) -> Bool {
        guard let templateId = detail.habit.templateId,
              let template = dataModel.habitTemplate(withId: templateId) else {
            return false
        }

        return template.phase == phase
    }

    @objc private func habitDataChanged() {
        reloadHabits()
    }
}

extension AllHabitsViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        sections.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        sections[section].habits.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: HabitRingCell.identifier,
            for: indexPath
        ) as? HabitRingCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: sections[indexPath.section].habits[indexPath.item])
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: HabitProgressSectionHeaderView.identifier,
                for: indexPath
              ) as? HabitProgressSectionHeaderView else {
            return UICollectionReusableView()
        }

        let section = sections[indexPath.section]
        header.configure(title: section.title ?? "", count: section.habits.count)
        return header
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = sections[indexPath.section].habits[indexPath.item]
        let vc = HabitDetailViewController()
        vc.habitTitle = item.habit.title
        vc.completedDays = item.completedDays
        vc.elapsedDays = item.elapsedDays
        vc.missedDays = item.missedDays
        vc.pendingDays = item.pendingDays
        vc.currentStreak = item.currentStreak
        vc.bestStreak = item.bestStreak
        vc.completionPercent = item.completionPercent
        vc.totalDays = max(item.scheduledDays, 1)
        vc.dayStates = HabitDataModel.shared.dayStates(for: item.habit.habitId)
        vc.completedDayIndices = Set(
            item.habit.assignedDates.enumerated().compactMap { index, date in
                item.habit.status(for: date) == .approved ? index : nil
            }
        )

        navigationController?.pushViewController(vc, animated: true)
    }
}

extension AllHabitsViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        guard sections[section].title != nil else { return .zero }
        return CGSize(width: collectionView.bounds.width, height: 38)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = collectionView.bounds.width - 32
        return CGSize(width: width, height: 134)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        12
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        12
    }
}

private final class HabitProgressSectionHeaderView: UICollectionReusableView {

    static let identifier = "HabitProgressSectionHeaderView"

    private let titleLabel = UILabel()
    private let countLabel = UILabel()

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
        titleLabel.text = nil
        countLabel.text = nil
    }

    func configure(title: String, count: Int) {
        titleLabel.text = title
        countLabel.text = count == 1 ? "1 habit" : "\(count) habits"
    }

    private func setupUI() {
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen

        countLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        countLabel.textColor = AppTheme.mutedText
        countLabel.textAlignment = .right

        [titleLabel, countLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: countLabel.leadingAnchor, constant: -12),

            countLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            countLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}
