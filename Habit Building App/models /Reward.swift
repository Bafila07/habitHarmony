//
//  Reward.swift
//  Habit Building App
//
//  Created by GEU on 04/05/26.
//

import Foundation

final class RewardDataModel {

    static let shared = RewardDataModel()

    static let defaultRewards: [Reward] = [
        Reward(id: UUID(uuidString: "48DB8B65-A301-4E41-8A69-CEB2CE1C53A1")!, name: "Evening Ice Cream Treat with Family", entries: []),
        Reward(id: UUID(uuidString: "86D506E4-982E-43E7-8685-06D7F63734F2")!, name: "Watch a Movie Together on Weekend", entries: []),
        Reward(id: UUID(uuidString: "0B32D6D7-67B3-4F65-A561-899F22A8832D")!, name: "Special Pizza Night at Home", entries: []),
        Reward(id: UUID(uuidString: "5FD32870-8AE8-46DB-97CA-63B684978F1D")!, name: "Choose the Dinner Menu for the Day", entries: []),
        Reward(id: UUID(uuidString: "E010D97D-E891-4475-B7B1-B7FA9D6A8E6A")!, name: "Extra 30 Minutes of Cartoon Time", entries: []),
        Reward(id: UUID(uuidString: "68282977-76C9-4A2C-A939-B852D9E4D3F8")!, name: "Family Game Night", entries: []),
        Reward(id: UUID(uuidString: "26953A21-AFB0-4354-A71E-20FA4C6591EC")!, name: "Pick Tomorrow's Breakfast", entries: []),
        Reward(id: UUID(uuidString: "5838F347-6013-40CE-B549-8F872371E65E")!, name: "Bake Cookies Together", entries: []),
        Reward(id: UUID(uuidString: "6F1FEC35-5349-4A74-8F58-99D7154F9C63")!, name: "Choose the Weekend Dessert", entries: []),
        Reward(id: UUID(uuidString: "5869166B-D219-488A-9C0E-9C8E83F972BB")!, name: "Story Time with a Favorite Book", entries: []),
        Reward(id: UUID(uuidString: "2DEDA38B-FB1C-422D-9ED4-62FD6DA682D4")!, name: "Trip to the Park or Playground", entries: []),
        Reward(id: UUID(uuidString: "196F88D4-FF8E-4E02-9DBD-16BE52B0760A")!, name: "Pick the Music for the Car Ride", entries: []),
        Reward(id: UUID(uuidString: "FC2E3B7D-F187-4E42-915B-D497349C0290")!, name: "Build a Fort at Home", entries: []),
        Reward(id: UUID(uuidString: "105F6893-55DF-41B4-B522-38B94E4E6543")!, name: "Choose a Family Activity", entries: []),
        Reward(id: UUID(uuidString: "859E5359-5009-4108-A250-0A20FE2CA09C")!, name: "Extra Bedtime Story", entries: [])
    ]

    private var rewards: [Reward]
    private let storageKey = "habitHarmony.rewards"

    private init() {
        rewards = RewardDataModel.loadRewards(from: storageKey)
    }

    func getRewards() -> [Reward] {
        return rewards
    }

    func reward(with id: UUID) -> Reward? {
        return rewards.first { $0.id == id }
    }

    func addReward(name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        rewards.append(Reward(id: UUID(), name: trimmedName, entries: []))
        saveRewards()
    }

    func addEntry(to rewardID: UUID, title: String, date: Date) {
        let entry = RewardEntry(id: UUID(), rewardId: rewardID, title: title, date: date)

        if let index = rewards.firstIndex(where: { $0.id == rewardID }) {
            rewards[index].entries.append(entry)
            saveRewards()
        }
    }

    func getEntries(for rewardID: UUID) -> [RewardEntry] {
        return rewards.first(where: { $0.id == rewardID })?.entries ?? []
    }

    private static func loadRewards(from key: String) -> [Reward] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Reward].self, from: data) else {
            return defaultRewards
        }

        return decoded.isEmpty ? defaultRewards : decoded
    }

    private func saveRewards() {
        guard let data = try? JSONEncoder().encode(rewards) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

let sampleRewards: [Reward] = RewardDataModel.defaultRewards
