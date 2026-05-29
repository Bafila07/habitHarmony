import UIKit

struct ProgressOverview {
    let activeHabits: Int
    let elapsedDays: Int
    let completedDays: Int
    let pendingDays: Int
    let missedDays: Int
    let percent: Double
    let bestStreak: Int
}

struct HabitProgressDetail {
    let habit: Habit
    let scheduledDays: Int
    let elapsedDays: Int
    let completedDays: Int
    let pendingDays: Int
    let missedDays: Int
    let currentStreak: Int
    let bestStreak: Int
    let completionPercent: Double
    let isActive: Bool
}

struct CategoryProgressSummary {
    let category: HabitPhase
    let activeHabits: Int
    let trackedDays: Int
    let completedDays: Int
    let percent: Double
}

struct TraitProgressSummary {
    let trait: String
    let percent: Double
    let totalHabits: Int
}

enum ProgressInsightKind {
    case missedHabits
    case improvement
    case bestTrait
    case consistency
}

enum ProgressHabitFilter {
    case all
    case active
    case needsAttention
    case highConsistency
    case phase(HabitPhaseType, String)

    var title: String {
        switch self {
        case .all:
            return "All Habits"
        case .active:
            return "Active Habits"
        case .needsAttention:
            return "Needs Attention"
        case .highConsistency:
            return "High Consistency"
        case .phase(_, let title):
            return "\(title) Habits"
        }
    }

    var emptyMessage: String {
        switch self {
        case .all:
            return "No habits are active yet. Add a habit to start tracking progress."
        case .active:
            return "No active habits yet. Schedule a habit to see it here."
        case .needsAttention:
            return "No habits need attention right now."
        case .highConsistency:
            return "Complete more habit days to build a high-consistency list."
        case .phase(_, let title):
            return "No \(title.lowercased()) habits match this insight yet."
        }
    }
}

struct ProgressInsight {
    let kind: ProgressInsightKind
    let title: String
    let value: String
    let message: String
    let tintColor: UIColor
    let habitFilter: ProgressHabitFilter
}

extension HabitPhase {
    var displayTitle: String {
        title.replacingOccurrences(of: " Phase", with: "")
    }
}

final class ProgressManager {

    static let shared = ProgressManager()

    private let dataModel = HabitDataModel.shared
    private let calendar = Calendar.current

    private init() {}

    func overview(through date: Date = Date()) -> ProgressOverview {
        let details = habitDetails(through: date)
        let activeHabits = details.filter(\.isActive).count
        let elapsedDays = details.reduce(0) { $0 + $1.elapsedDays }
        let completedDays = details.reduce(0) { $0 + $1.completedDays }
        let pendingDays = details.reduce(0) { $0 + $1.pendingDays }
        let missedDays = details.reduce(0) { $0 + $1.missedDays }
        let bestStreak = details.map(\.bestStreak).max() ?? 0
        let percent = elapsedDays == 0 ? 0 : (Double(completedDays) / Double(elapsedDays)) * 100

        return ProgressOverview(
            activeHabits: activeHabits,
            elapsedDays: elapsedDays,
            completedDays: completedDays,
            pendingDays: pendingDays,
            missedDays: missedDays,
            percent: percent,
            bestStreak: bestStreak
        )
    }

    func habitDetails(through date: Date = Date()) -> [HabitProgressDetail] {
        let today = calendar.startOfDay(for: date)

        return dataModel.getUserAddedHabits()
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .map { habit in
                let scheduledDates = normalizedDates(habit.assignedDates)
                let elapsedDates = scheduledDates.filter { $0 <= today }
                let completedDays = elapsedDates.filter { habit.status(for: $0) == .approved }.count
                let pendingDays = elapsedDates.filter { habit.status(for: $0) == .pendingApproval }.count
                let missedDays = elapsedDates.filter { day in
                    let status = habit.status(for: day)
                    return status == .notDone || status == .rejected
                }.count
                let streaks = streakSummary(for: habit, scheduledDates: elapsedDates)
                let percent = elapsedDates.isEmpty ? 0 : (Double(completedDays) / Double(elapsedDates.count)) * 100
                let isActive = scheduledDates.contains { $0 >= today }

                return HabitProgressDetail(
                    habit: habit,
                    scheduledDays: scheduledDates.count,
                    elapsedDays: elapsedDates.count,
                    completedDays: completedDays,
                    pendingDays: pendingDays,
                    missedDays: missedDays,
                    currentStreak: streaks.current,
                    bestStreak: streaks.best,
                    completionPercent: percent,
                    isActive: isActive
                )
            }
    }

    func topCategorySummaries(through date: Date = Date()) -> [CategoryProgressSummary] {
        dataModel.getPhases().map { phase in
            let summary = dataModel.phaseProgressSummary(for: phase.type, through: date)
            return CategoryProgressSummary(
                category: phase,
                activeHabits: summary.activeHabits,
                trackedDays: summary.elapsedDays,
                completedDays: summary.completedDays,
                percent: Double(summary.percent)
            )
        }
    }

    func traitSummaries(through date: Date = Date()) -> [TraitProgressSummary] {
        var totals: [String: (completed: Int, elapsed: Int, habits: Set<String>)] = [:]

        for detail in habitDetails(through: date) {
            let traits = traitsForHabit(detail.habit)

            for trait in traits {
                var total = totals[trait, default: (completed: 0, elapsed: 0, habits: [])]
                total.completed += detail.completedDays
                total.elapsed += detail.elapsedDays
                total.habits.insert(detail.habit.habitId)
                totals[trait] = total
            }
        }

        return totals.map { item in
            let total = item.value
            let percent = total.elapsed == 0 ? 0 : (Double(total.completed) / Double(total.elapsed)) * 100
            return TraitProgressSummary(
                trait: item.key,
                percent: percent,
                totalHabits: total.habits.count
            )
        }
        .sorted {
            if $0.percent == $1.percent {
                return $0.trait.localizedCaseInsensitiveCompare($1.trait) == .orderedAscending
            }
            return $0.percent > $1.percent
        }
    }

    func insights(through date: Date = Date()) -> [ProgressInsight] {
        let overview = overview(through: date)
        let categories = topCategorySummaries(through: date)
        let trackedCategories = categories.filter { $0.trackedDays > 0 }

        guard overview.elapsedDays > 0 else {
            return [
                ProgressInsight(
                    kind: .consistency,
                    title: "Start tracking",
                    value: "0%",
                    message: "Complete a scheduled habit day to unlock insights.",
                    tintColor: AppTheme.neutral,
                    habitFilter: .all
                ),
                ProgressInsight(
                    kind: .bestTrait,
                    title: "Active habits",
                    value: "\(overview.activeHabits)",
                    message: "New habits will appear here as soon as they are scheduled.",
                    tintColor: AppTheme.darkGreen,
                    habitFilter: .active
                )
            ]
        }

        let bestCategory = trackedCategories.max { $0.percent < $1.percent }
        let focusCategory = trackedCategories.min { $0.percent < $1.percent }

        return [
            ProgressInsight(
                kind: .consistency,
                title: "Overall consistency",
                value: "\(Int(overview.percent.rounded()))%",
                message: "\(overview.completedDays)/\(overview.elapsedDays) days completed.",
                tintColor: AppTheme.progressColor(for: overview.percent),
                habitFilter: .all
            ),
            ProgressInsight(
                kind: .missedHabits,
                title: "Needs attention",
                value: "\(overview.missedDays)",
                message: "\(overview.missedDays) missed or rejected days.",
                tintColor: overview.missedDays == 0 ? AppTheme.primaryGreen : AppTheme.warning,
                habitFilter: .needsAttention
            ),
            ProgressInsight(
                kind: .bestTrait,
                title: "Best phase",
                value: bestCategory?.category.displayTitle ?? "None",
                message: bestCategory.map { "\($0.completedDays)/\($0.trackedDays) days done." }
                    ?? "Complete habits to reveal a leading phase.",
                tintColor: bestCategory?.category.color ?? AppTheme.darkGreen,
                habitFilter: bestCategory.map { .phase($0.category.type, $0.category.displayTitle) } ?? .all
            ),
            ProgressInsight(
                kind: .improvement,
                title: "Focus next",
                value: focusCategory.map { "\(Int($0.percent.rounded()))%" } ?? "0%",
                message: focusCategory.map { "Ease \($0.category.displayTitle.lowercased()) habits this week." }
                    ?? "Add more tracked days for a recommendation.",
                tintColor: focusCategory?.category.color ?? AppTheme.neutral,
                habitFilter: focusCategory.map { .phase($0.category.type, $0.category.displayTitle) } ?? .all
            )
        ]
    }

    private func traitsForHabit(_ habit: Habit) -> [String] {
        if let templateId = habit.templateId,
           let template = dataModel.habitTemplate(withId: templateId),
           !template.traits.isEmpty {
            return template.traits.map(\.title)
        }

        return ["Custom Habits"]
    }

    private func normalizedDates(_ dates: [Date]) -> [Date] {
        Array(Set(dates.map { calendar.startOfDay(for: $0) })).sorted()
    }

    private func streakSummary(for habit: Habit, scheduledDates: [Date]) -> (current: Int, best: Int) {
        var currentRun = 0
        var bestRun = 0

        for date in scheduledDates {
            if habit.status(for: date) == .approved {
                currentRun += 1
                bestRun = max(bestRun, currentRun)
            } else {
                currentRun = 0
            }
        }

        var current = 0
        for date in scheduledDates.reversed() {
            guard habit.status(for: date) == .approved else { break }
            current += 1
        }

        return (current, bestRun)
    }
}
