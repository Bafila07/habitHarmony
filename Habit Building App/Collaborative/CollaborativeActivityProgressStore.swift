import Foundation

extension Notification.Name {
    static let collaborativeActivityProgressDidChange = Notification.Name("collaborativeActivityProgressDidChange")
}

final class CollaborativeActivityProgressStore {

    static let shared = CollaborativeActivityProgressStore()

    private let defaults = UserDefaults.standard
    private let playCountsKey = "collaborative_activity_play_counts"

    private init() {}

    func playCount(for activityID: UUID) -> Int {
        playCounts()[activityID.uuidString] ?? 0
    }

    @discardableResult
    func markDone(for activityID: UUID) -> Int {
        var counts = playCounts()
        let updatedCount = (counts[activityID.uuidString] ?? 0) + 1
        counts[activityID.uuidString] = updatedCount
        defaults.set(counts, forKey: playCountsKey)

        NotificationCenter.default.post(name: .collaborativeActivityProgressDidChange, object: activityID)
        return updatedCount
    }

    private func playCounts() -> [String: Int] {
        defaults.dictionary(forKey: playCountsKey) as? [String: Int] ?? [:]
    }
}
