import Foundation
import FoundationModels

enum FoundationModelServiceError: LocalizedError {
    case unavailable(String)
    case busy
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .unavailable(let message):
            return message
        case .busy:
            return "The parenting assistant is still preparing a response."
        case .emptyResponse:
            return "The parenting assistant could not create a response."
        }
    }
}

@MainActor
final class FoundationModelService {

    static let shared = FoundationModelService()

    private var session: LanguageModelSession?
    private var activeInstructions: String?

    private init() {}

    var availabilityMessage: String? {
        let model = SystemLanguageModel.default

        switch model.availability {
        case .available:
            return nil
        case .unavailable(let reason):
            return message(for: reason)
        }
    }

    func resetSession() {
        session = nil
        activeInstructions = nil
    }

    func respond(
        to prompt: String,
        instructions: String,
        keepsContext: Bool
    ) async throws -> String {
        let model = SystemLanguageModel.default

        guard model.isAvailable else {
            throw FoundationModelServiceError.unavailable(
                availabilityMessage ?? "Apple Intelligence is not ready on this device yet."
            )
        }

        let shouldCreateSession = !keepsContext ||
            session == nil ||
            activeInstructions != instructions

        if shouldCreateSession {
            session = LanguageModelSession(instructions: instructions)
            activeInstructions = instructions
        }

        guard let session else {
            throw FoundationModelServiceError.emptyResponse
        }

        if session.isResponding {
            throw FoundationModelServiceError.busy
        }

        let response = try await session.respond(to: prompt)
        let content = response.content.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !content.isEmpty else {
            throw FoundationModelServiceError.emptyResponse
        }

        return content
    }

    func prewarm(with _: String? = nil, instructions: String) {
        guard SystemLanguageModel.default.isAvailable else { return }

        if session == nil || activeInstructions != instructions {
            session = LanguageModelSession(instructions: instructions)
            activeInstructions = instructions
        }

        session?.prewarm(promptPrefix: nil)
    }

    private func message(for reason: SystemLanguageModel.Availability.UnavailableReason) -> String {
        switch reason {
        case .deviceNotEligible:
            return "Apple Intelligence is not available on this device, so Habit Harmony is showing local parenting guidance."
        case .appleIntelligenceNotEnabled:
            return "Apple Intelligence is turned off. Turn it on in Settings to use on-device AI insights."
        case .modelNotReady:
            return "Apple Intelligence is still preparing its on-device model. Habit Harmony is showing local guidance for now."
        @unknown default:
            return "Apple Intelligence is not ready right now, so Habit Harmony is showing local parenting guidance."
        }
    }
}
