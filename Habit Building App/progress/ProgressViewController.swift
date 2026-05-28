import UIKit

struct ProgressOverview {
    let activeHabits: Int
    let completedDays: Int
    let elapsedDays: Int
    let bestStreak: Int

    var percent: Double {
        guard elapsedDays > 0 else { return 0 }
        return Double(completedDays) / Double(elapsedDays) * 100
    }
}

struct ProgressInsight {
    enum Kind {
        case missedHabits
        case improvement
        case bestTrait
        case consistency
    }

    let kind: Kind
    let title: String
    let value: String
    let message: String
    let tintColor: UIColor
}

struct CategoryProgressSummary {
    let displayTitle: String
    let percent: Double
    let color: UIColor
}

struct HabitProgressDetail {
    let habit: UserHabit
    let completedDays: Int
    let elapsedDays: Int
    let missedDays: Int
    let pendingDays: Int
    let currentStreak: Int
    let bestStreak: Int
    let scheduledDays: Int

    var completionPercent: Double {
        guard elapsedDays > 0 else { return 0 }
        return Double(completedDays) / Double(elapsedDays) * 100
    }
}

final class ProgressManager {
    static let shared = ProgressManager()

    private let model = HabitDataModel.shared
    private let calendar = Calendar.current

    private init() {}

    func overview() -> ProgressOverview {
        let details = habitDetails()
        return ProgressOverview(
            activeHabits: details.count,
            completedDays: details.reduce(0) { $0 + $1.completedDays },
            elapsedDays: details.reduce(0) { $0 + $1.elapsedDays },
            bestStreak: details.map(\.bestStreak).max() ?? 0
        )
    }

    func habitDetails() -> [HabitProgressDetail] {
        model.getUserHabits().map { habit in
            let dates = model.assignedDates(for: habit.id)
            let today = calendar.startOfDay(for: Date())
            let elapsedDates = dates.filter { calendar.startOfDay(for: $0) <= today }
            let completed = elapsedDates.filter { model.status(for: habit.id, date: $0) == .approved }.count
            let pending = elapsedDates.filter { model.status(for: habit.id, date: $0) == .pendingApproval }.count
            let missed = max(0, elapsedDates.count - completed - pending)

            return HabitProgressDetail(
                habit: habit,
                completedDays: completed,
                elapsedDays: elapsedDates.count,
                missedDays: missed,
                pendingDays: pending,
                currentStreak: streak(in: elapsedDates, habitId: habit.id, fromEndOnly: true),
                bestStreak: streak(in: elapsedDates, habitId: habit.id, fromEndOnly: false),
                scheduledDays: dates.count
            )
        }
    }

    func topCategorySummaries() -> [CategoryProgressSummary] {
        let details = habitDetails()
        let parentHabits = details.filter { $0.habit.createdBy.lowercased() == "parent" }
        let childHabits = details.filter { $0.habit.createdBy.lowercased() == "child" }

        return [
            CategoryProgressSummary(displayTitle: "Overall", percent: overview().percent, color: AppTheme.darkGreen),
            CategoryProgressSummary(displayTitle: "Parent", percent: percent(for: parentHabits), color: AppTheme.primaryGreen),
            CategoryProgressSummary(displayTitle: "Child", percent: percent(for: childHabits), color: AppTheme.warning)
        ]
    }

    func insights() -> [ProgressInsight] {
        let overview = overview()
        let details = habitDetails()
        let best = details.max { $0.completionPercent < $1.completionPercent }

        return [
            ProgressInsight(
                kind: .consistency,
                title: "Consistency",
                value: "\(Int(overview.percent.rounded()))%",
                message: overview.elapsedDays == 0 ? "Start completing habits to see progress." : "\(overview.completedDays) of \(overview.elapsedDays) days completed.",
                tintColor: AppTheme.progressColor(for: overview.percent)
            ),
            ProgressInsight(
                kind: .bestTrait,
                title: "Best Habit",
                value: best.map { "\(Int($0.completionPercent.rounded()))%" } ?? "0%",
                message: best?.habit.title ?? "No active habits yet.",
                tintColor: AppTheme.primaryGreen
            ),
            ProgressInsight(
                kind: .missedHabits,
                title: "Missed",
                value: "\(details.reduce(0) { $0 + $1.missedDays })",
                message: "Days that still need attention.",
                tintColor: AppTheme.warning
            ),
            ProgressInsight(
                kind: .improvement,
                title: "Best Streak",
                value: "\(overview.bestStreak)",
                message: "Longest completed run so far.",
                tintColor: AppTheme.darkGreen
            )
        ]
    }

    private func percent(for details: [HabitProgressDetail]) -> Double {
        let elapsed = details.reduce(0) { $0 + $1.elapsedDays }
        guard elapsed > 0 else { return 0 }
        let completed = details.reduce(0) { $0 + $1.completedDays }
        return Double(completed) / Double(elapsed) * 100
    }

    private func streak(in dates: [Date], habitId: String, fromEndOnly: Bool) -> Int {
        let sortedDates = dates.sorted()
        var current = 0
        var best = 0

        for date in sortedDates {
            if model.status(for: habitId, date: date) == .approved {
                current += 1
                best = max(best, current)
            } else {
                if fromEndOnly { current = 0 }
                current = 0
            }
        }

        return fromEndOnly ? current : best
    }
}

final class ProgressViewController: UIViewController {

    @IBOutlet private weak var chartContainerView: UIView!
    @IBOutlet private weak var collectionView: UICollectionView!

    private let traitChartView = TraitChartView()
    private let gridInsets = UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
    private let gridSpacing: CGFloat = 12

    private let headerView = UIView()
    private let headerTitleLabel = UILabel()
    private let headerMetricLabel = UILabel()
    private let headerChevron = UIImageView()

    private let progressManager = ProgressManager.shared
    private var insights: [ProgressInsight] = []
    private var overview: ProgressOverview?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Insights"
        view.backgroundColor = AppTheme.background
        setupChart()
        setupHeader()
        setupCollectionView()
        observeHabitChanges()
        loadData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }

    private func setupChart() {
        chartContainerView.backgroundColor = AppTheme.cardBackground
        chartContainerView.layer.cornerRadius = 24
        chartContainerView.layer.cornerCurve = .continuous
        chartContainerView.layer.borderWidth = 1
        chartContainerView.layer.borderColor = AppTheme.cardBorder.cgColor

        traitChartView.translatesAutoresizingMaskIntoConstraints = false
        chartContainerView.addSubview(traitChartView)

        NSLayoutConstraint.activate([
            traitChartView.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            traitChartView.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            traitChartView.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            traitChartView.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor)
        ])

        chartContainerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openTraitDetails)))
    }

    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerMetricLabel.translatesAutoresizingMaskIntoConstraints = false
        headerChevron.translatesAutoresizingMaskIntoConstraints = false

        headerTitleLabel.text = "Habit Insights"
        headerTitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        headerTitleLabel.textColor = AppTheme.darkGreen

        headerMetricLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        headerMetricLabel.textColor = AppTheme.mutedText
        headerMetricLabel.textAlignment = .right

        headerChevron.image = UIImage(systemName: "chevron.right")
        headerChevron.tintColor = AppTheme.darkGreen.withAlphaComponent(0.5)

        view.addSubview(headerView)
        [headerTitleLabel, headerMetricLabel, headerChevron].forEach(headerView.addSubview)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: chartContainerView.bottomAnchor, constant: 20),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            headerView.heightAnchor.constraint(equalToConstant: 30),
            headerTitleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            headerTitleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            headerChevron.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            headerChevron.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            headerChevron.widthAnchor.constraint(equalToConstant: 12),
            headerChevron.heightAnchor.constraint(equalToConstant: 12),
            headerMetricLabel.trailingAnchor.constraint(equalTo: headerChevron.leadingAnchor, constant: -8),
            headerMetricLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            headerMetricLabel.leadingAnchor.constraint(greaterThanOrEqualTo: headerTitleLabel.trailingAnchor, constant: 12)
        ])

        headerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openAllHabits)))
    }

    private func setupCollectionView() {
        collectionView.register(HabitProgressCell.self, forCellWithReuseIdentifier: HabitProgressCell.identifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true

        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
            layout.minimumLineSpacing = gridSpacing
            layout.minimumInteritemSpacing = gridSpacing
            layout.sectionInset = gridInsets
        }

        collectionView.contentInset.top = 44
        collectionView.scrollIndicatorInsets.top = 44
    }

    private func observeHabitChanges() {
        NotificationCenter.default.addObserver(self, selector: #selector(habitDataChanged), name: .habitDataDidChange, object: nil)
    }

    private func loadData() {
        overview = progressManager.overview()
        traitChartView.configure(with: progressManager.topCategorySummaries())
        insights = progressManager.insights()
        updateOverviewLabel()
        collectionView.reloadData()
    }

    private func updateOverviewLabel() {
        guard let overview else {
            headerMetricLabel.text = nil
            return
        }

        headerMetricLabel.text = "\(overview.activeHabits) active • \(Int(overview.percent.rounded()))%"
    }

    @objc private func openAllHabits() {
        navigationController?.pushViewController(AllHabitsViewController(), animated: true)
    }

    @objc private func openTraitDetails() {
        navigationController?.pushViewController(TraitDetailsViewController(), animated: true)
    }

    @objc private func habitDataChanged() {
        loadData()
    }
}

extension ProgressViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        insights.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: HabitProgressCell.identifier, for: indexPath) as? HabitProgressCell else {
            return UICollectionViewCell()
        }

        cell.configureInsight(insights[indexPath.row])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        openAllHabits()
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let availableWidth = collectionView.bounds.width - gridInsets.left - gridInsets.right - gridSpacing
        if collectionView.bounds.width < 390 {
            return CGSize(width: collectionView.bounds.width - gridInsets.left - gridInsets.right, height: 156)
        }

        return CGSize(width: floor(availableWidth / 2), height: 166)
    }
}
