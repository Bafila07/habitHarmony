import Foundation
import UIKit

// MARK: - Habit Data Model (ONLY PERSONAL HABITS)

class HabitDataModel {

    static let shared = HabitDataModel()

    private init() {
        loadPhases()
        loadHabits()
    }

    // MARK: - Data Storage

    private var phases: [HabitPhase] = []
    private var habits: [HabitList] = []
    private var habitCompletions: [HabitCompletion] = []

    // ✅ MAIN STORAGE FOR USER CREATED HABITS
    private var userAddedHabits: [Habit] = []

    // MARK: - USER HABITS (Core Feature)

    func addUserHabit(_ habit: Habit) {
        userAddedHabits.append(habit)
        print("✅ Habit added:", habit.title)
        print("📊 Total habits:", userAddedHabits.count)
    }

    func getUserAddedHabits() -> [Habit] {
        return userAddedHabits
    }

    func removeUserHabit(habitId: String) {
        userAddedHabits.removeAll { $0.habitId == habitId }
        habitCompletions.removeAll { $0.habitId == habitId }
    }

    // Prevent duplicate habit assignment on same date
    func assignedHabit(named title: String, overlapping dates: [Date]) -> Habit? {
        let normalizedTitle = normalize(title)
        let calendar = Calendar.current

        return userAddedHabits.first { habit in
            normalize(habit.title) == normalizedTitle &&
            habit.assignedDates.contains { assignedDate in
                dates.contains { newDate in
                    calendar.isDate(assignedDate, inSameDayAs: newDate)
                }
            }
        }
    }

    // Get habits for a specific date
    func getHabits(for date: Date) -> [Habit] {
        let calendar = Calendar.current

        return userAddedHabits.filter { habit in
            habit.assignedDates.contains {
                calendar.isDate($0, inSameDayAs: date)
            }
        }.map { habit in
            var updatedHabit = habit
            updatedHabit.status = habit.status(for: date)
            return updatedHabit
        }
    }

    // MARK: - STATUS MANAGEMENT

    func updateHabitStatus(habitId: String, status: HabitStatus) {
        guard let index = userAddedHabits.firstIndex(where: { $0.habitId == habitId }) else { return }
        userAddedHabits[index].status = status
    }

    func updateHabitStatus(habitId: String, status: HabitStatus, for date: Date) {
        guard let index = userAddedHabits.firstIndex(where: { $0.habitId == habitId }) else { return }
        userAddedHabits[index].setStatus(status, for: date)
    }

    func completeHabit(_ habitId: String) {
        habitCompletions.append(HabitCompletion(habitId: habitId, date: Date()))
    }

    func isHabitCompletedToday(_ habitId: String) -> Bool {
        return habitCompletions.contains {
            $0.habitId == habitId && Calendar.current.isDateInToday($0.date)
        }
    }

    // MARK: - HABIT TEMPLATES (Static JSON Habits)

    func addHabit(_ habit: HabitList) {
        habits.append(habit)
    }

    func getHabits(for phase: HabitPhaseType) -> [HabitList] {
        return habits.filter { $0.phase == phase }
    }

    func updateHabit(_ habit: HabitList) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[index] = habit
    }

    // MARK: - PHASES

    func getPhases() -> [HabitPhase] {
        return phases
    }

    private func loadPhases() {
        phases = [
            HabitPhase(title: "Foundation Phase", subtitle: "Helps build basic routines.", icon: "cube.fill", color: .systemOrange, type: .foundational),
            HabitPhase(title: "Growth Phase", subtitle: "Builds creativity.", icon: "leaf.fill", color: .systemGreen, type: .growth),
            HabitPhase(title: "Responsibility Phase", subtitle: "Builds independence.", icon: "briefcase.fill", color: UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0), type: .responsibility),
            HabitPhase(title: "Academics Phase", subtitle: "Improves learning.", icon: "book.fill", color: UIColor(red: 0.55, green: 0.45, blue: 0.95, alpha: 1.0), type: .academics)
        ]
    }

    // MARK: - LOAD JSON

    private func loadHabits() {
        habits = load("habits")
    }

    private func load<T: Decodable>(_ filename: String) -> [T] {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("❌ Failed to load \(filename).json")
            return []
        }

        return (try? JSONDecoder().decode([T].self, from: data)) ?? []
    }

    // MARK: - HELPERS

    private func normalize(_ text: String) -> String {
        return text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .lowercased()
    }

    // MARK: - PROGRESS

    func phaseProgress(for phase: HabitPhaseType) -> Float {
        let phaseHabits = habits.filter { $0.phase == phase }

        if phaseHabits.isEmpty { return 0 }

        let completed = phaseHabits.filter { isHabitCompletedToday($0.id) }

        return Float(completed.count) / Float(phaseHabits.count)
    }
}
class RewardDataModel {

    static let shared = RewardDataModel()
    private init() {}

    var rewards: [Reward] = []

    func addReward(name: String) {
        rewards.append(Reward(id: UUID(), name: name, entries: []))
    }

    func addEntry(to rewardID: UUID, title: String, date: Date) {
        let entry = RewardEntry(id: UUID(), rewardId: rewardID, title: title, date: date)
        if let index = rewards.firstIndex(where: { $0.id == rewardID }) {
            rewards[index].entries.append(entry)
        }
    }

    func getEntries(for rewardID: UUID) -> [RewardEntry] {
        rewards.first(where: { $0.id == rewardID })?.entries ?? []
    }
}

let sampleRewards: [Reward] = [
    Reward(id: UUID(), name: "Evening Ice Cream Treat with Family",  entries: []),
    Reward(id: UUID(), name: "Watch a Movie Together on Weekend",    entries: []),
    Reward(id: UUID(), name: "Special Pizza Night at Home",          entries: []),
    Reward(id: UUID(), name: "Choose the Dinner Menu for the Day",   entries: []),
    Reward(id: UUID(), name: "Extra 30 Minutes of Cartoon Time",     entries: []),
    Reward(id: UUID(), name: "Family Game Night",                    entries: []),
    Reward(id: UUID(), name: "Pick Tomorrow's Breakfast",            entries: []),
    Reward(id: UUID(), name: "Bake Cookies Together",                entries: []),
    Reward(id: UUID(), name: "Choose the Weekend Dessert",           entries: []),
    Reward(id: UUID(), name: "Story Time with a Favorite Book",      entries: []),
    Reward(id: UUID(), name: "Trip to the Park or Playground",       entries: []),
    Reward(id: UUID(), name: "Pick the Music for the Car Ride",      entries: []),
    Reward(id: UUID(), name: "Build a Fort at Home",                 entries: []),
    Reward(id: UUID(), name: "Choose a Family Activity",             entries: []),
    Reward(id: UUID(), name: "Extra Bedtime Story",                  entries: [])
]
