import Foundation
import UIKit
import FirebaseAuth
import FirebaseFirestore

// MARK: - Habit Data Model

final class HabitDataModel {

    static let shared = HabitDataModel()

    private var phases: [HabitPhase] = []
    private var habits: [HabitList] = []
    private var userHabits: [UserHabit] = []
    private var habitLogs: [HabitLog] = []
    private let persistence = HabitPersistenceManager.shared

    private let userHabitsStorageKey = "habitHarmony.userHabits"
    private let habitLogsStorageKey = "habitHarmony.habitLogs"
    private let customHabitsStorageKey = "habitHarmony.customHabitTemplates"
    private let customHabitIdPrefix = "custom-habit-"

    private var habitsListener: ListenerRegistration?
    private var logsListener: ListenerRegistration?

    private init() {
        loadPhases()
        loadHabits()
        loadUserData()
        setupFirestoreListeners()
    }

    // MARK: - User Habits

    func addUserHabit(_ habit: UserHabit) {
        if let index = userHabits.firstIndex(where: { $0.id == habit.id }) {
            userHabits[index] = habit
        } else {
            userHabits.append(habit)
        }

        saveUserHabits()
        if let uid = AuthManager.shared.currentUser?.uid {
            FirestoreManager.shared.syncUserHabit(userId: uid, habit: habit)
        }
        notifyDataChanged()
    }

    func addUserHabit(_ habit: Habit) {
        addUserHabit(makeUserHabit(from: habit))

        for (dateKey, status) in habit.dateStatuses {
            guard let date = dateFromKey(dateKey) else { continue }
            updateStatus(habitId: habit.habitId, date: date, status: status)
        }
    }

    func getUserHabits() -> [UserHabit] {
        return userHabits
    }

    func getHabitLogs() -> [HabitLog] {
        return habitLogs
    }

    func getUserAddedHabits() -> [Habit] {
        return userHabits.map { makeDisplayHabit(from: $0, for: Date()) }
    }

    func addCustomHabitTemplate(_ habit: HabitList) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
        } else {
            habits.append(habit)
        }

        saveCustomHabitTemplates()
        notifyDataChanged()
    }

    func customHabitExists(named name: String, in phase: HabitPhaseType) -> Bool {
        let normalizedName = normalize(name)

        return habits.contains { habit in
            habit.phase == phase && normalize(habit.title) == normalizedName
        }
    }

    func removeUserHabit(habitId: String) {
        userHabits.removeAll { $0.id == habitId }
        habitLogs.removeAll { $0.habitId == habitId }
        persistence.deleteUserHabit(habitId: habitId)
        if let uid = AuthManager.shared.currentUser?.uid {
            FirestoreManager.shared.deleteUserHabit(userId: uid, habitId: habitId)
        }
        saveUserHabits()
        saveHabitLogs()
        notifyDataChanged()
    }

    func assignedHabit(named name: String, overlapping dates: [Date]) -> Habit? {
        let normalizedName = normalize(name)

        return getUserAddedHabits().first { habit in
            normalize(habit.title) == normalizedName &&
            habit.assignedDates.contains { existingDate in
                dates.contains { Calendar.current.isDate(existingDate, inSameDayAs: $0) }
            }
        }
    }

    // MARK: - Habits For Date

    func getHabits(for date: Date) -> [Habit] {
        return userHabits
            .filter { isScheduled($0, on: date) }
            .map { makeDisplayHabit(from: $0, for: date) }
    }

    func allAssignedDates() -> [Date] {
        let dates = userHabits.flatMap { assignedDates(for: $0) }
        return Array(Set(dates.map { Calendar.current.startOfDay(for: $0) })).sorted()
    }

    func assignedDates(for habitId: String) -> [Date] {
        guard let habit = userHabits.first(where: { $0.id == habitId }) else {
            return []
        }

        return assignedDates(for: habit)
    }

    func dayStates(for habitId: String) -> [HabitDayState] {
        let today = Calendar.current.startOfDay(for: Date())

        return assignedDates(for: habitId).enumerated().map { index, date in
            let day = Calendar.current.startOfDay(for: date)
            return HabitDayState(
                date: day,
                status: status(for: habitId, date: day),
                isScheduled: true,
                isFuture: day > today,
                dayNumber: index + 1
            )
        }
    }

    // MARK: - Status

    func status(for habitId: String, date: Date) -> HabitStatus {
        return habitLogs.first {
            $0.habitId == habitId &&
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }?.status ?? .notDone
    }

    func updateStatus(habitId: String, date: Date, status: HabitStatus) {
        if let index = habitLogs.firstIndex(where: {
            $0.habitId == habitId &&
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }) {
            habitLogs[index].status = status
        } else {
            habitLogs.append(
                HabitLog(
                    id: UUID(),
                    habitId: habitId,
                    date: Calendar.current.startOfDay(for: date),
                    status: status
                )
            )
        }

        saveHabitLogs()
        if let uid = AuthManager.shared.currentUser?.uid,
           let log = habitLogs.first(where: { $0.habitId == habitId && Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            FirestoreManager.shared.syncHabitLog(userId: uid, log: log)
        }
        notifyDataChanged()
    }

    func updateHabitStatus(habitId: String, status: HabitStatus, for date: Date) {
        updateStatus(habitId: habitId, date: date, status: status)
    }

    func isHabitCompletedToday(_ habitId: String) -> Bool {
        return habitLogs.contains {
            $0.habitId == habitId &&
            Calendar.current.isDateInToday($0.date) &&
            $0.status == .approved
        }
    }

    // MARK: - Progress

    func getProgress(for habitId: String, from startDate: Date, to endDate: Date) -> HabitListProgress {
        guard let habit = userHabits.first(where: { $0.id == habitId }) else {
            let logs = habitLogs.filter {
                $0.habitId == habitId &&
                $0.date >= startDate &&
                $0.date <= endDate
            }

            return HabitListProgress(
                total: logs.count,
                completed: logs.filter { $0.status == .approved }.count
            )
        }

        let scheduledDates = assignedDates(for: habit).filter { date in
            date >= Calendar.current.startOfDay(for: startDate) &&
            date <= Calendar.current.startOfDay(for: endDate)
        }

        let completed = scheduledDates.filter {
            status(for: habit.id, date: $0) == .approved
        }.count
        let habitWeight = Double(totalTraitWeight(for: habit))

        return HabitListProgress(
            total: scheduledDates.count,
            completed: completed,
            weightedTotal: Double(scheduledDates.count) * habitWeight,
            weightedCompleted: Double(completed) * habitWeight
        )
    }

    func progressSummaries() -> [(habit: Habit, progress: HabitListProgress)] {
        return userHabits.map { userHabit in
            let dates = assignedDates(for: userHabit)
            let start = dates.first ?? userHabit.startDate
            let end = dates.last ?? userHabit.endDate ?? Date()

            return (
                makeDisplayHabit(from: userHabit, for: Date()),
                getProgress(for: userHabit.id, from: start, to: end)
            )
        }
    }

    func traitCompletionPercentages() -> [String: Double] {
        var totals: [String: (completedScore: Double, possibleScore: Double)] = [:]

        for summary in progressSummaries() {
            guard summary.progress.total > 0 else { continue }

            let traits = traitWeights(for: summary.habit)

            for trait in traits {
                var total = totals[trait.title] ?? (completedScore: 0, possibleScore: 0)
                total.completedScore += Double(summary.progress.completed) * Double(trait.weight)
                total.possibleScore += Double(summary.progress.total) * Double(trait.weight)
                totals[trait.title] = total
            }
        }

        return totals.reduce(into: [String: Double]()) { result, item in
            result[item.key] = item.value.possibleScore == 0
                ? 0
                : (item.value.completedScore / item.value.possibleScore) * 100
        }
    }

    func phaseProgressSummary(for phase: HabitPhaseType, through date: Date = Date()) -> HabitPhaseProgressSummary {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: date)
        let templateIds = Set(habits.filter { $0.phase == phase }.map(\.id))
        let phaseHabits = userHabits.filter { habit in
            habit.templateId.map { templateIds.contains($0) } ?? false
        }

        var scheduledDays = 0
        var elapsedDays = 0
        var completedDays = 0
        var pendingDays = 0
        var missedDays = 0
        var activeHabits = 0
        var completedHabits = 0
        var weightedElapsedScore: Double = 0
        var weightedCompletedScore: Double = 0

        for habit in phaseHabits {
            let dates = assignedDates(for: habit)
                .map { calendar.startOfDay(for: $0) }
                .sorted()
            let elapsedDates = dates.filter { $0 <= today }
            let habitWeight = Double(totalTraitWeight(for: habit))

            scheduledDays += dates.count
            elapsedDays += elapsedDates.count

            if dates.contains(where: { $0 >= today }) {
                activeHabits += 1
            }

            let approvedCount = elapsedDates.filter {
                status(for: habit.id, date: $0) == .approved
            }.count
            let pendingCount = elapsedDates.filter {
                status(for: habit.id, date: $0) == .pendingApproval
            }.count
            let missedCount = elapsedDates.filter { day in
                let dayStatus = status(for: habit.id, date: day)
                return dayStatus == .notDone || dayStatus == .rejected
            }.count

            completedDays += approvedCount
            pendingDays += pendingCount
            missedDays += missedCount
            weightedElapsedScore += Double(elapsedDates.count) * habitWeight
            weightedCompletedScore += Double(approvedCount) * habitWeight

            if !dates.isEmpty,
               dates.last.map({ $0 <= today }) == true,
               approvedCount == dates.count {
                completedHabits += 1
            }
        }

        return HabitPhaseProgressSummary(
            phase: phase,
            activeHabits: activeHabits,
            totalHabits: phaseHabits.count,
            scheduledDays: scheduledDays,
            elapsedDays: elapsedDays,
            completedDays: completedDays,
            pendingDays: pendingDays,
            missedDays: missedDays,
            completedHabits: completedHabits,
            weightedElapsedScore: weightedElapsedScore,
            weightedCompletedScore: weightedCompletedScore
        )
    }

    func phaseProgress(for phase: HabitPhaseType) -> Float {
        phaseProgressSummary(for: phase).progress
    }

    // MARK: - Habit Templates

    func addHabit(_ habit: HabitList) {
        habits.append(habit)
    }

    func getHabits(for phase: HabitPhaseType) -> [HabitList] {
        return habits.filter { $0.phase == phase }
    }

    func availableTraitOptions() -> [HabitTrait] {
        var seenTitles = Set<String>()
        var options: [HabitTrait] = []

        for habit in habits {
            for trait in habit.traits {
                let key = normalize(trait.title)
                guard !seenTitles.contains(key) else { continue }

                seenTitles.insert(key)
                options.append(
                    HabitTrait(
                        title: trait.title,
                        subtitle: trait.subtitle,
                        icon: trait.icon,
                        weight: 0
                    )
                )
            }
        }

        if options.isEmpty {
            return [
                HabitTrait(title: "Consistency", subtitle: "Repeat regularly", icon: "calendar", weight: 0),
                HabitTrait(title: "Responsibility", subtitle: "Own the habit", icon: "checkmark.circle", weight: 0),
                HabitTrait(title: "Focus", subtitle: "Stay attentive", icon: "scope", weight: 0)
            ]
        }

        return options.sorted {
            $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
        }
    }

    func updateHabit(_ habit: HabitList) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[index] = habit
    }

    func habitTemplate(withId id: String) -> HabitList? {
        return habits.first { $0.id == id }
    }

    func traitWeights(for habit: Habit) -> [HabitTraitWeight] {
        guard let templateId = habit.templateId,
              let template = habitTemplate(withId: templateId) else {
            return [HabitTraitWeight(title: "Custom Habits", subtitle: "Parent-created habit", icon: "star.fill", weight: 100)]
        }

        return traitWeights(for: template)
    }

    func traitWeights(for habit: UserHabit) -> [HabitTraitWeight] {
        guard let templateId = habit.templateId,
              let template = habitTemplate(withId: templateId) else {
            return [HabitTraitWeight(title: "Custom Habits", subtitle: "Parent-created habit", icon: "star.fill", weight: 100)]
        }

        return traitWeights(for: template)
    }

    func traitWeights(for template: HabitList) -> [HabitTraitWeight] {
        normalizedTraitWeights(for: template.traits)
    }

    // MARK: - Phases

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

    // MARK: - Loading

    private func loadHabits() {
        habits = load("habits")
        let customHabits = loadStored([HabitList].self, key: customHabitsStorageKey) ?? []
        let existingIds = Set(habits.map(\.id))
        habits.append(contentsOf: customHabits.filter { !existingIds.contains($0.id) })
    }

    private func load<T: Decodable>(_ filename: String) -> [T] {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("Failed to load \(filename).json")
            return []
        }

        do {
            return try JSONDecoder().decode([T].self, from: data)
        } catch {
            print("Failed to decode \(filename).json:", error)
            return []
        }
    }

    private func loadUserData() {
        userHabits = persistence.fetchUserHabits()
        habitLogs = persistence.fetchHabitLogs()

        if userHabits.isEmpty {
            let storedHabits = loadStored([UserHabit].self, key: userHabitsStorageKey) ?? []
            storedHabits.forEach { persistence.upsertUserHabit($0) }
            userHabits = storedHabits
        }

        if habitLogs.isEmpty {
            let storedLogs = loadStored([HabitLog].self, key: habitLogsStorageKey) ?? []
            storedLogs.forEach { persistence.upsertHabitLog($0) }
            habitLogs = storedLogs
        }
    }

    private func loadStored<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func saveUserHabits() {
        userHabits.forEach { persistence.upsertUserHabit($0) }
        saveStored(userHabits, key: userHabitsStorageKey)
    }

    private func saveHabitLogs() {
        habitLogs.forEach { persistence.upsertHabitLog($0) }
        saveStored(habitLogs, key: habitLogsStorageKey)
    }

    private func saveCustomHabitTemplates() {
        let customHabits = habits.filter { $0.id.hasPrefix(customHabitIdPrefix) }
        saveStored(customHabits, key: customHabitsStorageKey)
    }

    private func saveStored<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    // MARK: - Helpers

    private func makeDisplayHabit(from userHabit: UserHabit, for date: Date) -> Habit {
        return Habit(
            habitId: userHabit.id,
            title: userHabit.title,
            icon: userHabit.icon,
            status: status(for: userHabit.id, date: date),
            assignedDates: assignedDates(for: userHabit),
            templateId: userHabit.templateId,
            createdBy: userHabit.createdBy,
            dateStatuses: dateStatuses(for: userHabit.id)
        )
    }

    private func makeUserHabit(from habit: Habit) -> UserHabit {
        let dates = habit.assignedDates.map { Calendar.current.startOfDay(for: $0) }.sorted()
        let startDate = dates.first ?? Calendar.current.startOfDay(for: Date())
        let endDate = dates.last
        let frequency = Set(dates.map { Calendar.current.component(.weekday, from: $0) }).sorted()

        return UserHabit(
            id: habit.habitId,
            templateId: habit.templateId,
            title: habit.title,
            icon: habit.icon,
            startDate: startDate,
            endDate: endDate,
            frequency: frequency.isEmpty ? [Calendar.current.component(.weekday, from: startDate)] : frequency,
            createdBy: habit.createdBy
        )
    }

    private func assignedDates(for habit: UserHabit) -> [Date] {
        let calendar = Calendar.current
        var dates: [Date] = []
        var cursor = calendar.startOfDay(for: habit.startDate)
        let endDate = calendar.startOfDay(
            for: habit.endDate ?? calendar.date(byAdding: .day, value: 30, to: habit.startDate) ?? habit.startDate
        )

        while cursor <= endDate {
            let weekday = calendar.component(.weekday, from: cursor)
            if habit.frequency.contains(weekday) {
                dates.append(cursor)
            }

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = nextDate
        }

        return dates
    }

    private func isScheduled(_ habit: UserHabit, on date: Date) -> Bool {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)
        let startDate = calendar.startOfDay(for: habit.startDate)
        let endDate = habit.endDate.map { calendar.startOfDay(for: $0) }
        let weekday = calendar.component(.weekday, from: day)

        return day >= startDate &&
            (endDate == nil || day <= endDate!) &&
            habit.frequency.contains(weekday)
    }

    private func dateStatuses(for habitId: String) -> [String: HabitStatus] {
        return habitLogs
            .filter { $0.habitId == habitId }
            .reduce(into: [String: HabitStatus]()) { result, log in
                result[Habit.dateKey(for: log.date)] = log.status
            }
    }

    private func dateFromKey(_ key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }

        return Calendar.current.date(
            from: DateComponents(year: parts[0], month: parts[1], day: parts[2])
        )
    }

    private func normalize(_ text: String) -> String {
        return text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .lowercased()
    }

    private func totalTraitWeight(for habit: UserHabit) -> Int {
        traitWeights(for: habit).reduce(0) { $0 + $1.weight }
    }

    private func normalizedTraitWeights(for traits: [HabitTrait]) -> [HabitTraitWeight] {
        guard !traits.isEmpty else {
            return [HabitTraitWeight(title: "Custom Habits", subtitle: "Parent-created habit", icon: "star.fill", weight: 100)]
        }

        let clampedWeights = traits.map { min(max($0.weight, 0), 100) }
        let total = clampedWeights.reduce(0, +)

        if total == 100 {
            return zip(traits, clampedWeights).map { trait, weight in
                HabitTraitWeight(title: trait.title, subtitle: trait.subtitle, icon: trait.icon, weight: weight)
            }
        }

        if total == 0 {
            let base = 100 / traits.count
            let remainder = 100 % traits.count

            return traits.enumerated().map { index, trait in
                HabitTraitWeight(
                    title: trait.title,
                    subtitle: trait.subtitle,
                    icon: trait.icon,
                    weight: base + (index < remainder ? 1 : 0)
                )
            }
        }

        let exactWeights = clampedWeights.map { Double($0) * 100 / Double(total) }
        var roundedWeights = exactWeights.map { Int(floor($0)) }
        var remaining = 100 - roundedWeights.reduce(0, +)
        let priority = exactWeights
            .enumerated()
            .sorted { lhs, rhs in
                let lhsFraction = lhs.element - floor(lhs.element)
                let rhsFraction = rhs.element - floor(rhs.element)
                return lhsFraction > rhsFraction
            }

        for item in priority where remaining > 0 {
            roundedWeights[item.offset] += 1
            remaining -= 1
        }

        return zip(traits, roundedWeights).map { trait, weight in
            HabitTraitWeight(title: trait.title, subtitle: trait.subtitle, icon: trait.icon, weight: weight)
        }
    }

    private func notifyDataChanged() {
        NotificationCenter.default.post(name: .habitDataDidChange, object: self)
    }

    func setupFirestoreListeners() {
        habitsListener?.remove()
        logsListener?.remove()
        
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        habitsListener = db.collection("users").document(uid).collection("habits")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self, let documents = snapshot?.documents else { return }
                
                for doc in documents {
                    let data = doc.data()
                    guard let id = data["id"] as? String,
                          let title = data["title"] as? String,
                          let icon = data["icon"] as? String,
                          let startDateDouble = data["startDate"] as? Double else {
                        continue
                    }
                    
                    let templateId = data["templateId"] as? String
                    let startDate = Date(timeIntervalSince1970: startDateDouble)
                    let endDateDouble = data["endDate"] as? Double
                    let endDate = endDateDouble.map { Date(timeIntervalSince1970: $0) }
                    
                    let freqString = data["frequency"] as? String ?? ""
                    let frequency = freqString.split(separator: ",").compactMap { Int($0) }
                    let createdBy = data["createdBy"] as? String ?? ""
                    
                    let habit = UserHabit(
                        id: id,
                        templateId: templateId,
                        title: title,
                        icon: icon,
                        startDate: startDate,
                        endDate: endDate,
                        frequency: frequency,
                        createdBy: createdBy
                    )
                    self.persistence.upsertUserHabit(habit)
                }
                
                self.userHabits = self.persistence.fetchUserHabits()
                self.notifyDataChanged()
            }
            
        logsListener = db.collection("users").document(uid).collection("logs")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self, let documents = snapshot?.documents else { return }
                
                for doc in documents {
                    let data = doc.data()
                    guard let idString = data["id"] as? String,
                          let id = UUID(uuidString: idString),
                          let habitId = data["habitId"] as? String,
                          let dateDouble = data["dateValue"] as? Double,
                          let statusRaw = data["status"] as? String,
                          let status = HabitStatus(rawValue: statusRaw) else {
                        continue
                    }
                    
                    let log = HabitLog(
                        id: id,
                        habitId: habitId,
                        date: Date(timeIntervalSince1970: dateDouble),
                        status: status
                    )
                    self.persistence.upsertHabitLog(log)
                }
                
                self.habitLogs = self.persistence.fetchHabitLogs()
                self.notifyDataChanged()
            }
    }
}
