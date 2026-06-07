//
//  Memory.swift
//  Habit Harmony
//
//  Created by GEU on 10/04/26.
//

import Foundation

struct Memory {
    let id: UUID
    let title: String
    let date: Date
    let imageName: String   // Name of image asset in xcassets
}

enum MemorySource: String, Codable {
    case collaborativeCapture
    case legacy
}

struct MemoryModel: Codable {
    let id: UUID
    let title: String
    let tag: String
    let details: String
    let date: Date
    let imageData: Data
    let source: MemorySource

    init(
        id: UUID,
        title: String,
        tag: String = "",
        details: String = "",
        date: Date,
        imageData: Data,
        source: MemorySource = .collaborativeCapture
    ) {
        self.id = id
        self.title = title
        self.tag = tag
        self.details = details
        self.date = date
        self.imageData = imageData
        self.source = source
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case tag
        case details
        case date
        case imageData
        case source
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        tag = try container.decodeIfPresent(String.self, forKey: .tag) ?? ""
        details = try container.decodeIfPresent(String.self, forKey: .details) ?? ""
        date = try container.decode(Date.self, forKey: .date)
        imageData = try container.decode(Data.self, forKey: .imageData)
        source = try container.decodeIfPresent(MemorySource.self, forKey: .source) ?? .collaborativeCapture
    }
}
