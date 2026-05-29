//
//  phaseCollectionDataModel.swift
//  Habit Harmony
//
//  Created by GEU on 02/02/26.
//

import Foundation
import UIKit

// MARK: - PHASES

struct HabitPhase {
    let title: String
    let subtitle: String
    let icon: String
    let color: UIColor
    let type: HabitPhaseType
}

enum HabitPhaseType: String, Codable {
    case foundational
    case growth
    case responsibility
    case academics
}

// MARK: - COLLABORATIVE

struct CollaborativePhase {
    let title: String
    let subtitle: String
    let iconImage: String
}

struct CollaborativeActivityList: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let activityImage: String
    let durationMinutes: Int
    let preferredAge: Int
    let materialsLabel: String
    let needsMaterials: Bool
    let steps: [CollaborativeActivitySteps]
    let customBenefits: [ActivityBenefit]?

    var timeCategory: String {
        switch durationMinutes {
        case ..<15: return "quick"
        case 15..<30: return "medium"
        default: return "long"
        }
    }

    var timeLabel: String {
        "\(durationMinutes) min"
    }
}

struct ActivityBenefit: Codable {
    let title: String
    let subtitle: String
    let iconName: String
}

struct CollaborativeActivitySteps: Codable {
    let stepLabel: String
    let title: String
    let detail: String
    let imageName: String
    var isExpanded: Bool
}

// MARK: - HABIT TEMPLATE (STATIC)
struct HabitList: Identifiable, Codable {
    let id: String
    var title: String
    var icon: String
    var phase: HabitPhaseType
    var description: String

    var traits: [HabitTrait]

    var whyItMatters: HabitSection
    var ifIgnored: HabitSection
    var parentTips: HabitSection

    var motivationLine: String?
}

struct HabitTrait: Codable, Identifiable {
    let id = UUID()
    var title: String
    var subtitle: String
    var icon: String
    var weight: Int

    init(title: String, subtitle: String, icon: String, weight: Int) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.weight = min(max(weight, 0), 100)
    }
    
    private enum CodingKeys: String, CodingKey {
        case title
        case subtitle
        case icon
        case weight
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        subtitle = try container.decode(String.self, forKey: .subtitle)
        icon = try container.decode(String.self, forKey: .icon)
        weight = try container.decodeIfPresent(Int.self, forKey: .weight) ?? 0
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encode(subtitle, forKey: .subtitle)
        try container.encode(icon, forKey: .icon)
        try container.encode(weight, forKey: .weight)
    }
}

struct HabitTraitWeight: Equatable {
    let title: String
    let subtitle: String
    let icon: String
    let weight: Int
}

struct HabitSection: Codable {
    var title: String
    var subtitle: String?
    var points: [String]
    var type: SectionType
}

enum SectionType: String, Codable {
    case positive
    case negative
    case neutral
}

// MARK: - USER HABIT (INSTANCE)

struct UserHabit: Identifiable, Codable {
    let id: String
    let templateId: String? // optional link to HabitList

    var title: String
    var icon: String

    var startDate: Date
    var endDate: Date?

    var frequency: [Int] // 1-7 (weekday)

    var createdBy: String
}

// MARK: - DISPLAY HABIT

struct Habit: Identifiable, Codable {
    var id: String { habitId }
    
    let habitId: String
    var title: String
    var icon: String
    var status: HabitStatus
    var assignedDates: [Date]
    var startDate: Date?
    var endDate: Date?
    var templateId: String?
    var createdBy: String
    var dateStatuses: [String: HabitStatus]
    
    init(
        habitId: String,
        title: String,
        icon: String = "star.fill",
        status: HabitStatus = .notDone,
        assignedDates: [Date] = [],
        startDate: Date? = nil,
        endDate: Date? = nil,
        templateId: String? = nil,
        createdBy: String = "parent",
        dateStatuses: [String: HabitStatus] = [:]
    ) {
        self.habitId = habitId
        self.title = title
        self.icon = icon
        self.status = status
        self.assignedDates = assignedDates
        self.startDate = startDate
        self.endDate = endDate
        self.templateId = templateId
        self.createdBy = createdBy
        self.dateStatuses = dateStatuses
    }
    
    mutating func setStatus(_ status: HabitStatus, for date: Date) {
        self.status = status
        dateStatuses[Habit.dateKey(for: date)] = status
    }
    
    func status(for date: Date) -> HabitStatus {
        return dateStatuses[Habit.dateKey(for: date)] ?? status
    }
    
    static func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let normalized = calendar.startOfDay(for: date)
        let components = calendar.dateComponents([.year, .month, .day], from: normalized)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }
}

// MARK: - SINGLE SOURCE OF TRUTH (TRACKING)

struct HabitLog: Identifiable, Codable {
    let id: UUID
    let habitId: String
    let date: Date
    var status: HabitStatus
}

// MARK: - STATUS

enum HabitStatus: String, Codable {
    case notDone
    case approved
    case pendingApproval
    case rejected

    var displayText: String {
        switch self {
        case .notDone: return "Not Reviewed"
        case .approved: return "Done"
        case .pendingApproval: return "Pending"
        case .rejected: return "Rejected"
        }
    }
}

// MARK: - PROGRESS (DERIVED)

struct HabitListProgress {
    var total: Int
    var completed: Int
    var weightedTotal: Double
    var weightedCompleted: Double

    init(total: Int, completed: Int, weightedTotal: Double? = nil, weightedCompleted: Double? = nil) {
        self.total = total
        self.completed = completed
        self.weightedTotal = weightedTotal ?? Double(total * 100)
        self.weightedCompleted = weightedCompleted ?? Double(completed * 100)
    }

    var weightedPercent: Double {
        guard weightedTotal > 0 else { return 0 }
        return (weightedCompleted / weightedTotal) * 100
    }
}

struct HabitPhaseProgressSummary {
    let phase: HabitPhaseType
    let activeHabits: Int
    let totalHabits: Int
    let scheduledDays: Int
    let elapsedDays: Int
    let completedDays: Int
    let pendingDays: Int
    let missedDays: Int
    let completedHabits: Int
    let weightedElapsedScore: Double
    let weightedCompletedScore: Double

    var progress: Float {
        guard weightedElapsedScore > 0 else { return 0 }
        return Float(weightedCompletedScore / weightedElapsedScore)
    }

    var percent: Int {
        Int((Double(progress) * 100).rounded())
    }
}

struct HabitDayState {
    let date: Date
    let status: HabitStatus
    let isScheduled: Bool
    let isFuture: Bool
    let dayNumber: Int
}

extension Notification.Name {
    static let habitDataDidChange = Notification.Name("habitHarmony.habitDataDidChange")
}

// MARK: - REWARDS

struct Reward: Identifiable, Codable {
    var id: UUID
    var name: String
    var entries: [RewardEntry]

    var redeemCount: Int {
        entries.count
    }
}

struct RewardEntry: Identifiable, Codable {
    var id: UUID
    var rewardId: UUID
    var title: String
    var date: Date
}

// MARK: - COLOR EXTENSION

extension UIColor {
    convenience init(hex: String) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hex = hex.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)

        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}
