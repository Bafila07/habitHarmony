//
//  phaseCollectionDataModel.swift
//  Habit Harmony
//
//  Created by GEU on 02/02/26.
//

import Foundation
import UIKit

//new comment in all clones
struct HabitPhase {
    let title: String
    let subtitle: String
    let icon: String
    let color: UIColor
    let type: HabitPhaseType
}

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
        return "\(durationMinutes) min"
    }
}

struct CollaborativeActivitySteps: Codable {
    let stepLabel: String
    let title: String
    let detail: String
    let imageName: String
    var isExpanded: Bool
}

struct ActivityBenefit: Codable {
    let title: String
    let subtitle: String
    let iconName: String
}

extension CollaborativeActivityList {
    var benefits: [ActivityBenefit] {
        if let custom = customBenefits, !custom.isEmpty {
            return custom
        }
        return [
            ActivityBenefit(title: "Builds Connection", subtitle: "Strengthens trust and emotional closeness.", iconName: "heart.text.square"),
            ActivityBenefit(title: "Emotional Awareness", subtitle: "Helps children understand their feelings better.", iconName: "brain.head.profile"),
            ActivityBenefit(title: "Healthy Growth", subtitle: "Supports better behavior and decision making.", iconName: "leaf")
        ]
    }
}

enum HabitPhaseType: String, Codable {
    case foundational
    case growth
    case responsibility
    case academics
}

struct HabitCompletion {
    let habitId: String
    let date: Date
}

enum HabitStatus {
    case notDone
    case approved
    case pendingApproval
    case rejected

    var displayText: String {
        switch self {
        case .notDone:
            return "Not Reviewed"
        case .approved:
            return "Done"
        case .pendingApproval:
            return "Pending"
        case .rejected:
            return "Rejected"
        }
    }
}

struct HabitList: Identifiable, Codable {

    let id: String
    var title: String
    var icon: String
    var phase: HabitPhaseType
    var description: String

    // Top traits (small cards like Discipline, Focus, Order)
    var traits: [HabitTrait]

    // Sections
    var whyItMatters: HabitSection
    var ifIgnored: HabitSection
    var parentTips: HabitSection

    // Optional UI extras
    var motivationLine: String?
}

struct HabitTrait: Codable, Identifiable {
    let id = UUID()

    var title: String
    var subtitle: String
    var icon: String
}

struct HabitSection: Codable {

    var title: String
    var subtitle: String?
    var points: [String]

    // UI Styling (based on your design)
    var type: SectionType
}

enum SectionType: String, Codable {
    case positive  // green (Why it matters)
    case negative  // red (If ignored)
    case neutral  // blue (Parent tips)
}

struct Habit {
    let habitId: String
    var title: String
    var icon: String
    var status: HabitStatus
    var assignedDates: [Date]
    var dailyStatuses: [String: HabitStatus] = [:]

    func status(for date: Date) -> HabitStatus {
        return dailyStatuses[Self.dateKey(for: date)] ?? .notDone
    }

    mutating func setStatus(_ status: HabitStatus, for date: Date) {
        dailyStatuses[Self.dateKey(for: date)] = status
    }

    static func dateKey(for date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }
}

struct ChildHabitProgress {

    let childId: UUID
    var completions: [HabitCompletion]

}

struct Reward {
    var id: UUID
    var name: String
    var entries: [RewardEntry]

    var redeemCount: Int {
        return entries.count
    }
}

struct RewardEntry {
    var id: UUID
    var rewardId: UUID
    var title: String
    var date: Date
}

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

struct HabitListProgress{
    var total: Int
    var completed: Int
}

//any changes to be made will be reflected here
