import UIKit

struct ProgressOverview {
    let activeHabits: Int
    let elapsedDays: Int
    let completedDays: Int
    let pendingDays: Int
    let missedDays: Int
    let weightedElapsedScore: Double
    let weightedCompletedScore: Double
    let percent: Double
    let bestStreak: Int
}

struct HabitProgressDetail {
    let habit: Habit
    let traitWeights: [HabitTraitWeight]
    let scheduledDays: Int
    let elapsedDays: Int
    let completedDays: Int
    let pendingDays: Int
    let missedDays: Int
    let currentStreak: Int
    let bestStreak: Int
    let completionPercent: Double
    let weightedElapsedScore: Double
    let weightedCompletedScore: Double
    let isActive: Bool
}

struct CategoryProgressSummary {
    let category: HabitPhase
    let activeHabits: Int
    let trackedDays: Int
    let totalDays: Int
    let completedDays: Int
    let assignedHabits: Int
    let availableHabits: Int
    let dayCompletionPercent: Double
    let phaseCoveragePercent: Double
    let percent: Double
}

struct TraitProgressSummary {
    let trait: String
    let percent: Double
    let totalHabits: Int
    let averageWeight: Double
    let weightedElapsedScore: Double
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
    case focusNext(trait: String?, phase: HabitPhaseType?, title: String?)
    case phase(HabitPhaseType, String)
    case trait(String)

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
        case .focusNext(let trait, _, let title):
            if let trait {
                return "\(trait) Focus"
            }
            if let title {
                return "\(title) Focus"
            }
            return "Focus Next"
        case .phase(_, let title):
            return "\(title) Habits"
        case .trait(let trait):
            return "\(trait) Habits"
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
        case .focusNext:
            return "No focus habits need extra support right now."
        case .phase(_, let title):
            return "No \(title.lowercased()) habits match this insight yet."
        case .trait(let trait):
            return "No habits are linked to \(trait.lowercased()) yet."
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
        let weightedElapsedScore = details.reduce(0) { $0 + $1.weightedElapsedScore }
        let weightedCompletedScore = details.reduce(0) { $0 + $1.weightedCompletedScore }
        let bestStreak = details.map(\.bestStreak).max() ?? 0
        let percent = weightedElapsedScore == 0 ? 0 : (weightedCompletedScore / weightedElapsedScore) * 100

        return ProgressOverview(
            activeHabits: activeHabits,
            elapsedDays: elapsedDays,
            completedDays: completedDays,
            pendingDays: pendingDays,
            missedDays: missedDays,
            weightedElapsedScore: weightedElapsedScore,
            weightedCompletedScore: weightedCompletedScore,
            percent: percent,
            bestStreak: bestStreak
        )
    }

    func habitDetails(through date: Date = Date()) -> [HabitProgressDetail] {
        let today = calendar.startOfDay(for: date)

        return dataModel.getUserAddedHabits()
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .map { habit in
                let traitWeights = dataModel.traitWeights(for: habit)
                let totalTraitWeight = Double(traitWeights.reduce(0) { $0 + $1.weight })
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
                    traitWeights: traitWeights,
                    scheduledDays: scheduledDates.count,
                    elapsedDays: elapsedDates.count,
                    completedDays: completedDays,
                    pendingDays: pendingDays,
                    missedDays: missedDays,
                    currentStreak: streaks.current,
                    bestStreak: streaks.best,
                    completionPercent: percent,
                    weightedElapsedScore: Double(elapsedDates.count) * totalTraitWeight,
                    weightedCompletedScore: Double(completedDays) * totalTraitWeight,
                    isActive: isActive
                )
            }
    }

    func topCategorySummaries(through date: Date = Date()) -> [CategoryProgressSummary] {
        dataModel.getPhases().map { phase in
            let summary = dataModel.phaseProgressSummary(for: phase.type, through: date)
            let availableHabits = dataModel.getHabits(for: phase.type).count
            let assignedHabits = summary.totalHabits
            let dayCompletionPercent = summary.scheduledDays == 0
                ? 0
                : (Double(summary.completedDays) / Double(summary.scheduledDays)) * 100
            let phaseCoveragePercent = availableHabits == 0
                ? 0
                : (Double(assignedHabits) / Double(availableHabits)) * 100
            let phaseScore = summary.scheduledDays == 0 || assignedHabits == 0
                ? 0
                : (dayCompletionPercent * 0.7) + (phaseCoveragePercent * 0.3)

            return CategoryProgressSummary(
                category: phase,
                activeHabits: summary.activeHabits,
                trackedDays: summary.elapsedDays,
                totalDays: summary.scheduledDays,
                completedDays: summary.completedDays,
                assignedHabits: assignedHabits,
                availableHabits: availableHabits,
                dayCompletionPercent: dayCompletionPercent,
                phaseCoveragePercent: phaseCoveragePercent,
                percent: phaseScore
            )
        }
    }

    func traitSummaries(through date: Date = Date()) -> [TraitProgressSummary] {
        var totals: [String: (completedScore: Double, elapsedScore: Double, assignedWeight: Double, habits: Set<String>)] = [:]

        for detail in habitDetails(through: date) {
            for trait in detail.traitWeights {
                let weight = Double(trait.weight)
                var total = totals[trait.title, default: (completedScore: 0, elapsedScore: 0, assignedWeight: 0, habits: [])]
                total.completedScore += Double(detail.completedDays) * weight
                total.elapsedScore += Double(detail.elapsedDays) * weight
                total.assignedWeight += weight
                total.habits.insert(detail.habit.habitId)
                totals[trait.title] = total
            }
        }

        return totals.map { item in
            let total = item.value
            let percent = total.elapsedScore == 0 ? 0 : (total.completedScore / total.elapsedScore) * 100
            return TraitProgressSummary(
                trait: item.key,
                percent: percent,
                totalHabits: total.habits.count,
                averageWeight: total.habits.isEmpty ? 0 : total.assignedWeight / Double(total.habits.count),
                weightedElapsedScore: total.elapsedScore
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
        let trackedCategories = categories.filter { $0.totalDays > 0 }
        let traits = traitSummaries(through: date)
        let trackedTraits = traits.filter { $0.weightedElapsedScore > 0 }
        let details = habitDetails(through: date)
        let needsAttentionCount = details.filter {
            $0.elapsedDays > 0 && $0.completedDays == 0
        }.count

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
        let bestTrait = trackedTraits.max { $0.percent < $1.percent }
        let focusTrait = trackedTraits.min { $0.percent < $1.percent }

        return [
            ProgressInsight(
                kind: .consistency,
                title: "Overall consistency",
                value: "\(Int(overview.percent.rounded()))%",
                message: "\(overview.completedDays)/\(overview.elapsedDays) days completed.",
                tintColor: AppTheme.progressColor(for: overview.percent),
                habitFilter: .highConsistency
            ),
            ProgressInsight(
                kind: .missedHabits,
                title: "Needs attention",
                value: "\(needsAttentionCount)",
                message: needsAttentionCount == 1
                    ? "1 habit has no completed days."
                    : "\(needsAttentionCount) habits have no completed days.",
                tintColor: needsAttentionCount == 0 ? AppTheme.primaryGreen : AppTheme.warning,
                habitFilter: .needsAttention
            ),
            ProgressInsight(
                kind: .bestTrait,
                title: "Best trait",
                value: bestTrait?.trait ?? bestCategory?.category.displayTitle ?? "None",
                message: bestTrait.map { "Weighted at \(Int($0.averageWeight.rounded()))% across \($0.totalHabits) habits." }
                    ?? "Complete habits to reveal a leading trait.",
                tintColor: bestTrait.map { AppTheme.progressColor(for: $0.percent) }
                    ?? bestCategory?.category.color
                    ?? AppTheme.darkGreen,
                habitFilter: bestTrait.map { .trait($0.trait) }
                    ?? bestCategory.map { .phase($0.category.type, $0.category.displayTitle) }
                    ?? .all
            ),
            ProgressInsight(
                kind: .improvement,
                title: "Focus next",
                value: focusTrait.map { "\(Int($0.percent.rounded()))%" }
                    ?? focusCategory.map { "\(Int($0.percent.rounded()))%" }
                    ?? "0%",
                message: focusTrait.map { "Give extra support to \($0.trait.lowercased()) habits this week." }
                    ?? focusCategory.map { "Ease \($0.category.displayTitle.lowercased()) habits this week." }
                    ?? "Add more tracked days for a recommendation.",
                tintColor: focusTrait.map { AppTheme.progressColor(for: $0.percent) }
                    ?? focusCategory?.category.color
                    ?? AppTheme.neutral,
                habitFilter: .focusNext(
                    trait: focusTrait?.trait,
                    phase: focusCategory?.category.type,
                    title: focusCategory?.category.displayTitle
                )
            )
        ]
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
