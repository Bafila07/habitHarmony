import Foundation
import UIKit

final class ProgressManager {

    static let shared = ProgressManager()

    private let dataModel: HabitDataModel
    private let calendar: Calendar

    init(dataModel: HabitDataModel = .shared, calendar: Calendar = .current) {
        self.dataModel = dataModel
        self.calendar = calendar
    }

    func traitSummaries() -> [TraitProgressSummary] {
        var buckets: [String: (completed: Int, total: Int)] = [:]

        for detail in habitDetails() where detail.elapsedDays > 0 {
            let template = detail.habit.templateId.flatMap { dataModel.habitTemplate(withId: $0) }
            let traits = template?.traits.map(\.title) ?? []

            for trait in traits {
                let current = buckets[trait] ?? (completed: 0, total: 0)
                buckets[trait] = (
                    completed: current.completed + detail.completedDays,
                    total: current.total + detail.elapsedDays
                )
            }
        }

        for trait in allKnownTraitNames() where buckets[trait] == nil {
            buckets[trait] = (completed: 0, total: 0)
        }

        return buckets
            .map { key, value in
                TraitProgressSummary(
                    trait: key,
                    percent: value.total == 0 ? 0 : (Double(value.completed) / Double(value.total)) * 100,
                    completedHabits: value.completed,
                    totalHabits: value.total
                )
            }
            .sorted { lhs, rhs in
                if lhs.percent == rhs.percent { return lhs.trait < rhs.trait }
                return lhs.percent > rhs.percent
            }
    }

    func categorySummaries() -> [CategoryProgressSummary] {
        let traitLookup = Dictionary(uniqueKeysWithValues: traitSummaries().map { ($0.trait, $0) })

        return TraitCategory.allCases
            .map { category in
                let traits = category.traits.compactMap { traitLookup[$0] }
                let activeTraits = traits.filter { $0.totalHabits > 0 }
                let values = activeTraits.isEmpty ? traits : activeTraits
                let percent = values.isEmpty ? 0 : values.map(\.percent).reduce(0, +) / Double(values.count)

                return CategoryProgressSummary(category: category, percent: percent, traits: traits)
            }
            .sorted { $0.percent > $1.percent }
    }

    func topCategorySummaries(limit: Int = 3) -> [CategoryProgressSummary] {
        Array(categorySummaries().prefix(limit))
    }

    func habitDetails() -> [HabitProgressDetail] {
        dataModel.progressSummaries()
            .map { habit, _ in detail(for: habit) }
            .sorted { $0.completionPercent > $1.completionPercent }
    }

    func overview() -> ProgressOverview {
        let habits = habitDetails()
        let today = calendar.startOfDay(for: Date())
        let activeHabits = habits.filter { detail in
            detail.habit.assignedDates
                .map { calendar.startOfDay(for: $0) }
                .contains { $0 >= today }
        }.count

        return ProgressOverview(
            totalHabits: habits.count,
            activeHabits: activeHabits,
            scheduledDays: habits.reduce(0) { $0 + $1.scheduledDays },
            elapsedDays: habits.reduce(0) { $0 + $1.elapsedDays },
            completedDays: habits.reduce(0) { $0 + $1.completedDays },
            pendingDays: habits.reduce(0) { $0 + $1.pendingDays },
            missedDays: habits.reduce(0) { $0 + $1.missedDays },
            bestStreak: habits.map(\.bestStreak).max() ?? 0
        )
    }

    func insights() -> [ProgressInsight] {
        let habits = habitDetails()
        let traits = traitSummaries().filter { $0.totalHabits > 0 }
        let missed = habits.reduce(0) { $0 + $1.missedDays }
        let completed = habits.reduce(0) { $0 + $1.completedDays }
        let elapsed = habits.reduce(0) { $0 + $1.elapsedDays }
        let consistency = elapsed == 0 ? 0 : (Double(completed) / Double(elapsed)) * 100
        let weakest = traits.sorted { $0.percent < $1.percent }.first
        let strongest = traits.first

        return [
            ProgressInsight(
                kind: .missedHabits,
                title: "Missed Habits",
                value: "\(missed)",
                message: missed == 0 ? "No missed scheduled days so far" : "Reset the easiest missed routine first",
                tintColor: AppTheme.danger
            ),
            ProgressInsight(
                kind: .improvement,
                title: "Needs Focus",
                value: weakest.map { "\(Int($0.percent.rounded()))%" } ?? "0%",
                message: weakest.map { "Use a smaller cue for \($0.trait) this week" } ?? "Add habits to begin tracking",
                tintColor: AppTheme.warning
            ),
            ProgressInsight(
                kind: .bestTrait,
                title: "Strongest Trait",
                value: strongest.map { "\(Int($0.percent.rounded()))%" } ?? "0%",
                message: strongest.map { "\($0.trait) is trending well" } ?? "No completed habits yet",
                tintColor: AppTheme.primaryGreen
            ),
            ProgressInsight(
                kind: .consistency,
                title: "Consistency",
                value: "\(Int(consistency.rounded()))%",
                message: consistencyMessage(for: consistency),
                tintColor: AppTheme.darkGreen
            )
        ]
    }

    func detail(for habit: Habit) -> HabitProgressDetail {
        let today = calendar.startOfDay(for: Date())
        let scheduledDates = habit.assignedDates
            .map { calendar.startOfDay(for: $0) }
            .sorted()
        let elapsedDates = scheduledDates.filter { $0 <= today }
        let completedDates = elapsedDates.filter { dataModel.status(for: habit.habitId, date: $0) == .approved }
        let pendingDates = elapsedDates.filter { dataModel.status(for: habit.habitId, date: $0) == .pendingApproval }
        let missedDates = elapsedDates.filter { date in
            let status = dataModel.status(for: habit.habitId, date: date)
            return status == .notDone || status == .rejected
        }
        let completionPercent = elapsedDates.isEmpty ? 0 : (Double(completedDates.count) / Double(elapsedDates.count)) * 100

        return HabitProgressDetail(
            habit: habit,
            scheduledDays: scheduledDates.count,
            elapsedDays: elapsedDates.count,
            completedDays: completedDates.count,
            missedDays: missedDates.count,
            pendingDays: pendingDates.count,
            currentStreak: currentStreak(in: elapsedDates, habitId: habit.habitId),
            bestStreak: bestStreak(in: elapsedDates, habitId: habit.habitId),
            completionPercent: completionPercent
        )
    }

    private func currentStreak(in dates: [Date], habitId: String) -> Int {
        var streak = 0

        for date in dates.reversed() {
            if dataModel.status(for: habitId, date: date) == .approved {
                streak += 1
            } else if date <= calendar.startOfDay(for: Date()) {
                break
            }
        }

        return streak
    }

    private func bestStreak(in dates: [Date], habitId: String) -> Int {
        var best = 0
        var current = 0

        for date in dates {
            if dataModel.status(for: habitId, date: date) == .approved {
                current += 1
                best = max(best, current)
            } else {
                current = 0
            }
        }

        return best
    }

    private func allKnownTraitNames() -> [String] {
        dataModel.getPhases()
            .flatMap { dataModel.getHabits(for: $0.type) }
            .flatMap(\.traits)
            .map(\.title)
            .uniqued()
            .sorted()
    }

    private func consistencyMessage(for percent: Double) -> String {
        switch percent {
        case 80...100:
            return "Very steady routine"
        case 50..<80:
            return "Momentum is building"
        case 1..<50:
            return "Small daily wins will help"
        default:
            return "Start with one habit today"
        }
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
