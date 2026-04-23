//
//  collaborativeModel.swift
//  Habit Building App
//
//  Created by GEU on 23/04/26.
//

import Foundation

class CollaborativeDataModel {
    
    static let shared = CollaborativeDataModel()
    
    private init() {
        loadCollaborativePhases()
        loadCollaborativeActivities()
    }
    
    private var collaborativePhases: [CollaborativePhase] = []
    private var collaborativeActivities: [CollaborativeActivityList] = []
    
    // MARK: - Phases
    
    func getCollaborativePhases() -> [CollaborativePhase] {
        return collaborativePhases
    }
    
    private func loadCollaborativePhases() {
        collaborativePhases = [
            CollaborativePhase(title: "Collaborative Space", subtitle: "Build habits together", iconImage: "collaborative")
        ]
    }
    
    // MARK: - Activities
    
    func getCollaborativeActivities() -> [CollaborativeActivityList] {
        return collaborativeActivities
    }
    
    private func loadCollaborativeActivities() {
        collaborativeActivities = load("collaborative_activities")
    }
    
    func getActivities(for filter: String) -> [CollaborativeActivityList] {
        guard filter != "all" else { return collaborativeActivities }
        return collaborativeActivities.filter { $0.timeCategory == filter }
    }
    
    func getActivitiesBySection() -> [(title: String, icon: String, items: [CollaborativeActivityList])] {
        return [
            ("Quick Picks", "⚡", collaborativeActivities.filter { $0.timeCategory == "quick" }),
            ("Learning Activities", "📚", collaborativeActivities.filter { $0.timeCategory == "medium" }),
            ("Creative Activities", "🎨", collaborativeActivities.filter { $0.timeCategory == "long" })
        ]
    }
    
    // MARK: - JSON Loader
    
    private func load<T: Decodable>(_ filename: String) -> [T] {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        
        return (try? JSONDecoder().decode([T].self, from: data)) ?? []
    }
    
}
