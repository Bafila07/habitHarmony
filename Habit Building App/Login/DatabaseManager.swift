//
//  DatabaseManager.swift
//  habitSignIn
//
//  Created by GEU on 28/03/26.
//

import Foundation
import SQLite3

struct UserProfile {
    let name: String
    let email: String
    let dateOfBirth: Date?
    let gender: String
    let childName: String
    let childDateOfBirth: Date?
    let childGender: String
    let childrenCount: Int
    let language: String

    var role: String {
        switch gender.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "female", "mother":
            return "Mother"
        case "male", "father":
            return "Father"
        default:
            return gender.isEmpty ? "Parent" : gender
        }
    }
}

class DatabaseManager {

    static let shared = DatabaseManager()
    var db: OpaquePointer?
    private let currentUserEmailKey = "habitHarmony.currentUserEmail"

    private init() {
        openDatabase()
        createTable()
        migrateUsersTableIfNeeded()
    }

    // MARK: - Open DB
    func openDatabase() {
        let fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)
            .first!
            .appendingPathComponent("users.sqlite")

        if sqlite3_open(fileURL.path, &db) == SQLITE_OK {
            sqlite3_busy_timeout(db, 2000)
            sqlite3_exec(db, "PRAGMA journal_mode=WAL;", nil, nil, nil)
        } else {
            print("Error opening database")
        }
    }

    // MARK: - Create Table
    func createTable() {
        let query = """
            CREATE TABLE IF NOT EXISTS users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE,
            password TEXT,
            full_name TEXT,
            dob REAL,
            gender TEXT,
            child_name TEXT,
            child_dob REAL,
            child_gender TEXT,
            children_count INTEGER DEFAULT 0,
            language TEXT DEFAULT 'English');
            """

        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }

    func getAllHabits() -> [Habit] {

        var habits: [Habit] = []

        let query = "SELECT * FROM habits"

        var statement: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {

            while sqlite3_step(statement) == SQLITE_ROW {

                let id = text(at: 0, in: statement)
                let title = text(at: 1, in: statement)

                // TEMP (adjust based on your DB structure)
                let habit = Habit(
                    habitId: id,
                    title: title,
                    icon: "star",  // Default icon
                    status: .pendingApproval,
                    assignedDates: []
                )

                habits.append(habit)
            }
        }

        sqlite3_finalize(statement)

        return habits
    }

    // MARK: - Insert User (Signup)
    func insertUser(
        email: String,
        password: String,
        name: String = "",
        dateOfBirth: Date? = nil,
        gender: String = "",
        childName: String = "",
        childDateOfBirth: Date? = nil,
        childGender: String = "",
        childrenCount: Int = 0,
        language: String = "English"
    ) -> Bool {
        let query = """
            INSERT INTO users (
                email, password, full_name, dob, gender,
                child_name, child_dob, child_gender, children_count, language
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """

        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {

            sqlite3_bind_text(stmt, 1, (email as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (password as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 3, (name as NSString).utf8String, -1, nil)

            if let dateOfBirth {
                sqlite3_bind_double(stmt, 4, dateOfBirth.timeIntervalSince1970)
            } else {
                sqlite3_bind_null(stmt, 4)
            }

            sqlite3_bind_text(stmt, 5, (gender as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 6, (childName as NSString).utf8String, -1, nil)

            if let childDateOfBirth {
                sqlite3_bind_double(stmt, 7, childDateOfBirth.timeIntervalSince1970)
            } else {
                sqlite3_bind_null(stmt, 7)
            }

            sqlite3_bind_text(stmt, 8, (childGender as NSString).utf8String, -1, nil)
            sqlite3_bind_int(stmt, 9, Int32(childrenCount))
            sqlite3_bind_text(stmt, 10, (language as NSString).utf8String, -1, nil)

            if sqlite3_step(stmt) == SQLITE_DONE {
                sqlite3_finalize(stmt)
                setCurrentUser(email: email)
                return true
            }
        }

        sqlite3_finalize(stmt)
        return false
    }

    // MARK: - Validate Login
    func validateUser(email: String, password: String) -> Bool {
        let query = "SELECT * FROM users WHERE email = ? AND password = ?"

        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {

            sqlite3_bind_text(stmt, 1, (email as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (password as NSString).utf8String, -1, nil)

            if sqlite3_step(stmt) == SQLITE_ROW {
                sqlite3_finalize(stmt)
                setCurrentUser(email: email)
                return true
            }
        }

        sqlite3_finalize(stmt)
        return false
    }

    func currentUserProfile() -> UserProfile? {
        let currentEmail = UserDefaults.standard.string(forKey: currentUserEmailKey)
        let query: String

        if currentEmail?.isEmpty == false {
            query = """
                SELECT email, full_name, dob, gender, child_name, child_dob, child_gender, children_count, language
                FROM users
                WHERE email = ?
                LIMIT 1
                """
        } else {
            query = """
                SELECT email, full_name, dob, gender, child_name, child_dob, child_gender, children_count, language
                FROM users
                ORDER BY id DESC
                LIMIT 1
                """
        }

        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return nil }
        defer { sqlite3_finalize(stmt) }

        if let currentEmail, !currentEmail.isEmpty {
            sqlite3_bind_text(stmt, 1, (currentEmail as NSString).utf8String, -1, nil)
        }

        guard sqlite3_step(stmt) == SQLITE_ROW else { return fallbackUserProfile() }

        return UserProfile(
            name: text(at: 1, in: stmt).ifEmpty(UserDefaults.standard.string(forKey: "userName") ?? "Parent"),
            email: text(at: 0, in: stmt),
            dateOfBirth: date(at: 2, in: stmt),
            gender: text(at: 3, in: stmt).ifEmpty(UserDefaults.standard.string(forKey: "parentGender") ?? "Parent"),
            childName: text(at: 4, in: stmt).ifEmpty(UserDefaults.standard.string(forKey: "childName") ?? ""),
            childDateOfBirth: date(at: 5, in: stmt),
            childGender: text(at: 6, in: stmt),
            childrenCount: Int(sqlite3_column_int(stmt, 7)),
            language: text(at: 8, in: stmt).ifEmpty("English")
        )
    }

    func clearCurrentUser() {
        UserDefaults.standard.removeObject(forKey: currentUserEmailKey)
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
    }

    // MARK: - Check Email Exists (for Forgot Password)
    func isEmailExists(email: String) -> Bool {
        let query = "SELECT * FROM users WHERE email = ?"

        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {

            sqlite3_bind_text(stmt, 1, (email as NSString).utf8String, -1, nil)

            if sqlite3_step(stmt) == SQLITE_ROW {
                sqlite3_finalize(stmt)
                return true
            }
        }

        sqlite3_finalize(stmt)
        return false
    }

    // MARK: - Update Password
    func updatePassword(email: String, newPassword: String) -> Bool {
        let query = "UPDATE users SET password = ? WHERE email = ?"

        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {

            sqlite3_bind_text(stmt, 1, (newPassword as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (email as NSString).utf8String, -1, nil)

            if sqlite3_step(stmt) == SQLITE_DONE {
                sqlite3_finalize(stmt)
                return true
            }
        }

        sqlite3_finalize(stmt)
        return false
    }

    // MARK: - Update User Profile
    func updateUserProfile(
        email: String,
        name: String,
        dob: Date?,
        gender: String,
        childName: String,
        childDob: Date?,
        childGender: String,
        childrenCount: Int,
        language: String
    ) -> Bool {
        let query = """
            UPDATE users SET
                full_name = ?,
                dob = ?,
                gender = ?,
                child_name = ?,
                child_dob = ?,
                child_gender = ?,
                children_count = ?,
                language = ?
            WHERE email = ?
            """

        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (name as NSString).utf8String, -1, nil)

            if let dob = dob {
                sqlite3_bind_double(stmt, 2, dob.timeIntervalSince1970)
            } else {
                sqlite3_bind_null(stmt, 2)
            }

            sqlite3_bind_text(stmt, 3, (gender as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 4, (childName as NSString).utf8String, -1, nil)

            if let childDob = childDob {
                sqlite3_bind_double(stmt, 5, childDob.timeIntervalSince1970)
            } else {
                sqlite3_bind_null(stmt, 5)
            }

            sqlite3_bind_text(stmt, 6, (childGender as NSString).utf8String, -1, nil)
            sqlite3_bind_int(stmt, 7, Int32(childrenCount))
            sqlite3_bind_text(stmt, 8, (language as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 9, (email as NSString).utf8String, -1, nil)

            if sqlite3_step(stmt) == SQLITE_DONE {
                sqlite3_finalize(stmt)
                return true
            }
        }

        sqlite3_finalize(stmt)
        return false
    }

    private func setCurrentUser(email: String) {
        UserDefaults.standard.set(email, forKey: currentUserEmailKey)
    }

    private func migrateUsersTableIfNeeded() {
        let columns = existingColumns(in: "users")
        let migrations: [(name: String, sql: String)] = [
            ("full_name", "ALTER TABLE users ADD COLUMN full_name TEXT;"),
            ("dob", "ALTER TABLE users ADD COLUMN dob REAL;"),
            ("gender", "ALTER TABLE users ADD COLUMN gender TEXT;"),
            ("child_name", "ALTER TABLE users ADD COLUMN child_name TEXT;"),
            ("child_dob", "ALTER TABLE users ADD COLUMN child_dob REAL;"),
            ("child_gender", "ALTER TABLE users ADD COLUMN child_gender TEXT;"),
            ("children_count", "ALTER TABLE users ADD COLUMN children_count INTEGER DEFAULT 0;"),
            ("language", "ALTER TABLE users ADD COLUMN language TEXT DEFAULT 'English';")
        ]

        for migration in migrations where !columns.contains(migration.name) {
            sqlite3_exec(db, migration.sql, nil, nil, nil)
        }
    }

    private func existingColumns(in table: String) -> Set<String> {
        var statement: OpaquePointer?
        var columns = Set<String>()
        let query = "PRAGMA table_info(\(table));"

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            return columns
        }

        defer { sqlite3_finalize(statement) }

        while sqlite3_step(statement) == SQLITE_ROW {
            if let columnName = sqlite3_column_text(statement, 1) {
                columns.insert(String(cString: columnName))
            }
        }

        return columns
    }

    private func text(at index: Int32, in statement: OpaquePointer?) -> String {
        guard let value = sqlite3_column_text(statement, index) else { return "" }
        return String(cString: value)
    }

    private func date(at index: Int32, in statement: OpaquePointer?) -> Date? {
        guard sqlite3_column_type(statement, index) != SQLITE_NULL else { return nil }
        return Date(timeIntervalSince1970: sqlite3_column_double(statement, index))
    }

    private func fallbackUserProfile() -> UserProfile? {
        let defaults = UserDefaults.standard
        let name = defaults.string(forKey: "userName") ?? ""
        let gender = defaults.string(forKey: "parentGender") ?? ""
        let childName = defaults.string(forKey: "childName") ?? ""

        guard !name.isEmpty || !gender.isEmpty || !childName.isEmpty else {
            return nil
        }

        return UserProfile(
            name: name.ifEmpty("Parent"),
            email: defaults.string(forKey: currentUserEmailKey) ?? "Not set",
            dateOfBirth: nil,
            gender: gender.ifEmpty("Parent"),
            childName: childName,
            childDateOfBirth: nil,
            childGender: "",
            childrenCount: childName.isEmpty ? 0 : 1,
            language: "English"
        )
    }
}

private extension String {
    func ifEmpty(_ fallback: String) -> String {
        isEmpty ? fallback : self
    }
}
