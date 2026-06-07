import Foundation
import SQLite3

final class HabitPersistenceManager {

    static let shared = HabitPersistenceManager()

    private var db: OpaquePointer?
    private let calendar = Calendar.current
    private let transientDestructor = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    private init() {
        openDatabase()
        createTables()
    }

    deinit {
        sqlite3_close(db)
    }

    func fetchUserHabits() -> [UserHabit] {
        let query = """
            SELECT id, template_id, title, icon, start_date, end_date, frequency, created_by
            FROM user_habits
            ORDER BY start_date ASC, title ASC;
            """

        var statement: OpaquePointer?
        var habits: [UserHabit] = []

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            return []
        }

        defer { sqlite3_finalize(statement) }

        while sqlite3_step(statement) == SQLITE_ROW {
            let id = text(at: 0, in: statement)
            let templateId = nullableText(at: 1, in: statement)
            let title = text(at: 2, in: statement)
            let icon = text(at: 3, in: statement)
            let startDate = date(from: sqlite3_column_double(statement, 4))
            let endValue = sqlite3_column_type(statement, 5) == SQLITE_NULL ? nil : date(from: sqlite3_column_double(statement, 5))
            let frequency = text(at: 6, in: statement).split(separator: ",").compactMap { Int($0) }
            let createdBy = text(at: 7, in: statement)

            habits.append(
                UserHabit(
                    id: id,
                    templateId: templateId,
                    title: title,
                    icon: icon,
                    startDate: startDate,
                    endDate: endValue,
                    frequency: frequency,
                    createdBy: createdBy
                )
            )
        }

        return habits
    }

    func upsertUserHabit(_ habit: UserHabit) {
        let query = """
            INSERT INTO user_habits (id, template_id, title, icon, start_date, end_date, frequency, created_by)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                template_id = excluded.template_id,
                title = excluded.title,
                icon = excluded.icon,
                start_date = excluded.start_date,
                end_date = excluded.end_date,
                frequency = excluded.frequency,
                created_by = excluded.created_by;
            """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else { return }
        defer { sqlite3_finalize(statement) }

        bind(habit.id, at: 1, in: statement)
        bindNullable(habit.templateId, at: 2, in: statement)
        bind(habit.title, at: 3, in: statement)
        bind(habit.icon, at: 4, in: statement)
        sqlite3_bind_double(statement, 5, habit.startDate.timeIntervalSince1970)

        if let endDate = habit.endDate {
            sqlite3_bind_double(statement, 6, endDate.timeIntervalSince1970)
        } else {
            sqlite3_bind_null(statement, 6)
        }

        bind(habit.frequency.map(String.init).joined(separator: ","), at: 7, in: statement)
        bind(habit.createdBy, at: 8, in: statement)
        sqlite3_step(statement)
    }

    func deleteUserHabit(habitId: String) {
        execute("DELETE FROM user_habits WHERE id = ?;", values: [habitId])
        execute("DELETE FROM habit_logs WHERE habit_id = ?;", values: [habitId])
    }

    func fetchHabitLogs() -> [HabitLog] {
        let query = """
            SELECT id, habit_id, date_value, status
            FROM habit_logs
            ORDER BY date_value ASC;
            """

        var statement: OpaquePointer?
        var logs: [HabitLog] = []

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            return []
        }

        defer { sqlite3_finalize(statement) }

        while sqlite3_step(statement) == SQLITE_ROW {
            let id = UUID(uuidString: text(at: 0, in: statement)) ?? UUID()
            let habitId = text(at: 1, in: statement)
            let date = date(from: sqlite3_column_double(statement, 2))
            let status = HabitStatus(rawValue: text(at: 3, in: statement)) ?? .notDone

            logs.append(HabitLog(id: id, habitId: habitId, date: date, status: status))
        }

        return logs
    }

    func upsertHabitLog(_ log: HabitLog) {
        let normalizedDate = calendar.startOfDay(for: log.date)
        let query = """
            INSERT INTO habit_logs (id, habit_id, date_key, date_value, status)
            VALUES (?, ?, ?, ?, ?)
            ON CONFLICT(habit_id, date_key) DO UPDATE SET
                date_value = excluded.date_value,
                status = excluded.status;
            """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else { return }
        defer { sqlite3_finalize(statement) }

        bind(log.id.uuidString, at: 1, in: statement)
        bind(log.habitId, at: 2, in: statement)
        bind(Habit.dateKey(for: normalizedDate), at: 3, in: statement)
        sqlite3_bind_double(statement, 4, normalizedDate.timeIntervalSince1970)
        bind(log.status.rawValue, at: 5, in: statement)
        sqlite3_step(statement)
    }

    private func openDatabase() {
        guard let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("users.sqlite") else {
            return
        }

        if sqlite3_open(fileURL.path, &db) == SQLITE_OK {
            sqlite3_busy_timeout(db, 2000)
            sqlite3_exec(db, "PRAGMA journal_mode=WAL;", nil, nil, nil)
        } else {
            print("Error opening habit database")
        }
    }

    private func createTables() {
        sqlite3_exec(db, "PRAGMA foreign_keys = ON;", nil, nil, nil)

        let userHabitsTable = """
            CREATE TABLE IF NOT EXISTS user_habits(
                id TEXT PRIMARY KEY,
                template_id TEXT,
                title TEXT NOT NULL,
                icon TEXT NOT NULL,
                start_date REAL NOT NULL,
                end_date REAL,
                frequency TEXT NOT NULL,
                created_by TEXT NOT NULL
            );
            """

        let logsTable = """
            CREATE TABLE IF NOT EXISTS habit_logs(
                id TEXT PRIMARY KEY,
                habit_id TEXT NOT NULL,
                date_key TEXT NOT NULL,
                date_value REAL NOT NULL,
                status TEXT NOT NULL,
                UNIQUE(habit_id, date_key)
            );
            """

        sqlite3_exec(db, userHabitsTable, nil, nil, nil)
        sqlite3_exec(db, logsTable, nil, nil, nil)
    }

    private func execute(_ query: String, values: [String]) {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else { return }
        defer { sqlite3_finalize(statement) }

        for (index, value) in values.enumerated() {
            bind(value, at: Int32(index + 1), in: statement)
        }

        sqlite3_step(statement)
    }

    private func text(at index: Int32, in statement: OpaquePointer?) -> String {
        guard let pointer = sqlite3_column_text(statement, index) else { return "" }
        return String(cString: pointer)
    }

    private func nullableText(at index: Int32, in statement: OpaquePointer?) -> String? {
        guard sqlite3_column_type(statement, index) != SQLITE_NULL else { return nil }
        return text(at: index, in: statement)
    }

    private func bind(_ value: String, at index: Int32, in statement: OpaquePointer?) {
        sqlite3_bind_text(statement, index, (value as NSString).utf8String, -1, transientDestructor)
    }

    private func bindNullable(_ value: String?, at index: Int32, in statement: OpaquePointer?) {
        if let value {
            bind(value, at: index, in: statement)
        } else {
            sqlite3_bind_null(statement, index)
        }
    }

    private func date(from timeInterval: Double) -> Date {
        calendar.startOfDay(for: Date(timeIntervalSince1970: timeInterval))
    }
}
