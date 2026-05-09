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
            return AppTheme.primaryGreen
        case .learningGrowth:
            return AppTheme.lightGreen
        case .wellbeing:
            return AppTheme.darkGreen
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

struct ProgressOverview {
    let totalHabits: Int
    let activeHabits: Int
    let scheduledDays: Int
    let elapsedDays: Int
    let completedDays: Int
    let pendingDays: Int
    let missedDays: Int
    let bestStreak: Int

    var percent: Double {
        guard elapsedDays > 0 else { return 0 }
        return (Double(completedDays) / Double(elapsedDays)) * 100
    }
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
