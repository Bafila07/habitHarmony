import UIKit

struct CustomHabitFormModel {

    enum ValidationError: LocalizedError {
        case missingName
        case missingDescription
        case missingTraits
        case duplicateHabit

        var errorDescription: String? {
            switch self {
            case .missingName:
                return "Add a habit name before continuing."
            case .missingDescription:
                return "Add a short description before continuing."
            case .missingTraits:
                return "Select at least one trait for this habit."
            case .duplicateHabit:
                return "A habit with this name already exists in the selected phase."
            }
        }
    }

    var name: String = ""
    var description: String = ""
    var selectedPhase: HabitPhase
    var selectedTraits: [HabitTrait] = []

    private let dataModel: HabitDataModel

    init(phases: [HabitPhase], dataModel: HabitDataModel = .shared) {
        self.dataModel = dataModel
        selectedPhase = phases.first ?? HabitPhase(
            title: "Foundation Phase",
            subtitle: "Helps build basic routines.",
            icon: "cube.fill",
            color: .systemOrange,
            type: .foundational
        )
    }

    func validatedTemplate() throws -> HabitList {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else { throw ValidationError.missingName }
        guard !trimmedDescription.isEmpty else { throw ValidationError.missingDescription }
        guard !selectedTraits.isEmpty else { throw ValidationError.missingTraits }
        guard !dataModel.customHabitExists(named: trimmedName, in: selectedPhase.type) else {
            throw ValidationError.duplicateHabit
        }

        return HabitList(
            id: "custom-habit-\(UUID().uuidString)",
            title: trimmedName,
            icon: "sparkles",
            phase: selectedPhase.type,
            description: trimmedDescription,
            traits: weightedTraits(),
            whyItMatters: HabitSection(
                title: "Why it matters",
                subtitle: trimmedDescription,
                points: [
                    "Builds a routine around \(trimmedName.lowercased()).",
                    "Supports the traits selected by the parent."
                ],
                type: .positive
            ),
            ifIgnored: HabitSection(
                title: "If ignored",
                subtitle: "Small missed routines can become harder to restart.",
                points: [
                    "The child may need extra reminders.",
                    "Progress for the selected traits may slow down."
                ],
                type: .negative
            ),
            parentTips: HabitSection(
                title: "Parent tips",
                subtitle: "Keep this habit small and easy to repeat.",
                points: [
                    "Attach it to an existing daily routine.",
                    "Praise the effort as soon as the child completes it.",
                    "Adjust the duration if the habit feels too hard."
                ],
                type: .neutral
            ),
            motivationLine: "Small steps make this habit easier to repeat."
        )
    }

    private func weightedTraits() -> [HabitTrait] {
        let count = max(selectedTraits.count, 1)
        let baseWeight = 100 / count
        let remainder = 100 % count

        return selectedTraits.enumerated().map { index, trait in
            HabitTrait(
                title: trait.title,
                subtitle: trait.subtitle,
                icon: trait.icon,
                weight: baseWeight + (index < remainder ? 1 : 0)
            )
        }
    }
}
