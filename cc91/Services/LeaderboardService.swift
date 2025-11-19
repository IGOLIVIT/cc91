//
//  LeaderboardService.swift
//  cc91
//
//  Created on 2025-11-17.
//

import Foundation
import Combine

class LeaderboardService: ObservableObject {
    @Published var entries: [LeaderboardEntry] = []
    private let leaderboardKey = "leaderboard_entries"
    private let maxEntries = 100
    
    init() {
        loadEntries()
    }
    
    func addEntry(playerName: String, score: Int, level: Int) {
        let entry = LeaderboardEntry(
            playerName: playerName,
            score: score,
            level: level
        )
        
        entries.append(entry)
        entries.sort { $0.score > $1.score }
        
        // Keep only top entries
        if entries.count > maxEntries {
            entries = Array(entries.prefix(maxEntries))
        }
        
        saveEntries()
    }
    
    func getTopEntries(limit: Int = 10) -> [LeaderboardEntry] {
        return Array(entries.prefix(limit))
    }
    
    func getEntriesForLevel(_ level: Int) -> [LeaderboardEntry] {
        return entries.filter { $0.level == level }.sorted { $0.score > $1.score }
    }
    
    func clearLeaderboard() {
        entries.removeAll()
        saveEntries()
    }
    
    private func loadEntries() {
        if let data = UserDefaults.standard.data(forKey: leaderboardKey),
           let decoded = try? JSONDecoder().decode([LeaderboardEntry].self, from: data) {
            entries = decoded
        }
    }
    
    private func saveEntries() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: leaderboardKey)
        }
    }
}

