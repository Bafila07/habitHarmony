import Foundation
import UIKit

enum TraitCategory: String, CaseIterable {
    case selfManagement = "Self Management"
    case learningGrowth = "Learning Growth"
    case wellbeing = "Wellbeing"

    var displayTitle: String {
        switch self {
        case .selfManagement:
            return "Discipline"
        case .learningGrowth:
            return "Growth"
        case .wellbeing:
            return "Responsibility"
        }
    }

    var symbolName: String {
        switch self {
        case .selfManagement:
            return "target"
        case .learningGrowth:
            return "leaf.fill"
        case .wellbeing:
            return "shield.lefthalf.filled"
        }
    }

    var traits: [String] {
        switch self {
        case .selfManagement:
            return ["Discipline", "Consistency", "Order", "Self-Control"]
        case .learningGrowth:
            return ["Focus", "Awareness", "Confidence"]
        case .wellbeing:
            return ["Health", "Responsibility", "Independence"]
        }
    }

    var color: UIColor {
        switch self {
        case .selfManagement:
            return UIColor(red: 0.52, green: 0.86, blue: 0.32, alpha: 1.0)
        case .learningGrowth:
            return UIColor(red: 0.78, green: 0.91, blue: 0.69, alpha: 1.0)
        case .wellbeing:
            return UIColor(red: 0.00, green: 0.25, blue: 0.22, alpha: 1.0)
        }
    }
}

struct TraitProgressSummary {
    let trait: String
    let percent: Double
    let completedHabits: Int
    let totalHabits: Int
}

struct CategoryProgressSummary {
    let category: TraitCategory
    let percent: Double
    let traits: [TraitProgressSummary]
}

enum ProgressInsightKind {
    case missedHabits
    case improvement
    case bestTrait
    case consistency
}

struct ProgressInsight {
    let kind: ProgressInsightKind
    let title: String
    let value: String
    let message: String
    let tintColor: UIColor
}

struct HabitProgressDetail {
    let habit: Habit
    let scheduledDays: Int
    let elapsedDays: Int
    let completedDays: Int
    let missedDays: Int
    let pendingDays: Int
    let currentStreak: Int
    let bestStreak: Int
    let completionPercent: Double
}
