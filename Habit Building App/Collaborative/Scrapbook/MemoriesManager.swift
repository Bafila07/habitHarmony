//
//  MemoriesManager.swift
//  scrapbook
//
//  Created by GEU on 08/04/26.
//

import UIKit

struct MemoryCardDisplay {
    let id: UUID
    let title: String
    let tag: String
    let details: String
    let date: Date
    let image: UIImage
}

struct MemoryMonthDisplay {
    let monthStart: Date
    let title: String
    let coverImage: UIImage
    let itemCount: Int
    let memories: [MemoryCardDisplay]
}

final class MemoriesManager {

    static let shared = MemoriesManager()
    private init() {}

    private let memoryModelsKey = "memoriesData"

    func save(memory: MemoryModel) {
        var memories = fetchMemories()
        memories.append(memory)
        persist(memories)
    }

    func deleteMemory(id: UUID) {
        let updated = fetchMemories().filter { $0.id != id }
        persist(updated)
    }

    func fetchMemories() -> [MemoryModel] {
        guard let saved = UserDefaults.standard.data(forKey: memoryModelsKey) else { return [] }

        let decoded = (try? JSONDecoder().decode([MemoryModel].self, from: saved)) ?? []
        return decoded
            .filter { $0.source == .collaborativeCapture }
            .sorted { $0.date > $1.date }
    }

    func fetchMemoryCards() -> [MemoryCardDisplay] {
        fetchMemories().compactMap(makeCardDisplay(from:))
    }

    func fetchMonthlyHighlights() -> [MemoryMonthDisplay] {
        let grouped = Dictionary(grouping: fetchMemoryCards()) { monthStart(for: $0.date) }

        return grouped
            .compactMap { monthStart, memories in
                guard let coverImage = memories.sorted(by: { $0.date > $1.date }).first?.image else {
                    return nil
                }

                let sortedMemories = memories.sorted { $0.date > $1.date }
                return MemoryMonthDisplay(
                    monthStart: monthStart,
                    title: monthTitle(for: monthStart),
                    coverImage: coverImage,
                    itemCount: sortedMemories.count,
                    memories: sortedMemories
                )
            }
            .sorted { $0.monthStart > $1.monthStart }
    }

    func fetchMemories(inMonth date: Date) -> [MemoryCardDisplay] {
        let targetMonth = monthStart(for: date)
        return fetchMemoryCards()
            .filter { monthStart(for: $0.date) == targetMonth }
            .sorted { $0.date > $1.date }
    }

    func fetchMemories(on date: Date) -> [MemoryCardDisplay] {
        fetchMemoryCards()
            .filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date > $1.date }
    }

    func monthTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: monthStart(for: date))
    }

    private func persist(_ memories: [MemoryModel]) {
        if let encoded = try? JSONEncoder().encode(memories) {
            UserDefaults.standard.set(encoded, forKey: memoryModelsKey)
        }

        NotificationCenter.default.post(name: .memoryAdded, object: nil)
    }

    private func makeCardDisplay(from memory: MemoryModel) -> MemoryCardDisplay? {
        guard let image = UIImage(data: memory.imageData) else { return nil }

        return MemoryCardDisplay(
            id: memory.id,
            title: memory.title,
            tag: memory.tag,
            details: memory.details,
            date: memory.date,
            image: image
        )
    }

    private func monthStart(for date: Date) -> Date {
        let components = Calendar.current.dateComponents([.year, .month], from: date)
        return Calendar.current.date(from: components) ?? date
    }
}

extension Notification.Name {
    static let memoryAdded = Notification.Name("MemoryAdded")
}
