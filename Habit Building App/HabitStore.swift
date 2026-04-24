import Foundation

class HabitStore {

    static let shared = HabitStore()
    private init() {}

    private(set) var parentHabits: [Habit] = []

    var onHabitsUpdated: (() -> Void)?
    var onHabitApproved: (() -> Void)?
    var onHabitPendingApproval: ((Habit) -> Void)?

    func addHabit(
        habitId: String = UUID().uuidString,
        title: String,
        icon: String,
        assignedDates: [Date] = []
    ) {
        let parentHabit = Habit(
            habitId: habitId,
            title: title,
            icon: icon,
            status: .notDone,
            assignedDates: assignedDates
        )
        parentHabits.append(parentHabit)

        onHabitsUpdated?()
    }

    func removeHabit(habitId: String) {
        parentHabits.removeAll { $0.habitId == habitId }
        onHabitsUpdated?()
    }

    func parentApproved(habitId: String) {
        if let pi = parentHabits.firstIndex(where: { $0.habitId == habitId }) {
            parentHabits[pi].status = .approved
        }
        onHabitsUpdated?()
        onHabitApproved?()
    }

    func parentApproved(habitId: String, for date: Date) {
        if let index = parentHabits.firstIndex(where: { $0.habitId == habitId }) {
            parentHabits[index].setStatus(.approved, for: date)
        }
        onHabitsUpdated?()
        onHabitApproved?()
    }

    func parentRejected(habitId: String) {
        if let pi = parentHabits.firstIndex(where: { $0.habitId == habitId }) {
            parentHabits[pi].status = .notDone
        }
        onHabitsUpdated?()
    }

    func parentRejected(habitId: String, for date: Date) {
        if let index = parentHabits.firstIndex(where: { $0.habitId == habitId }) {
            parentHabits[index].setStatus(.rejected, for: date)
        }
        onHabitsUpdated?()
    }
}
