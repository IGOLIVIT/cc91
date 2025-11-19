//
//  GameLevel.swift
//  cc91
//
//  Created on 2025-11-17.
//

import Foundation

struct GameLevel: Identifiable, Codable {
    let id: UUID
    let levelNumber: Int
    var isUnlocked: Bool
    var isCompleted: Bool
    var bestScore: Int
    var stars: Int
    
    init(id: UUID = UUID(), levelNumber: Int, isUnlocked: Bool = false, isCompleted: Bool = false, bestScore: Int = 0, stars: Int = 0) {
        self.id = id
        self.levelNumber = levelNumber
        self.isUnlocked = isUnlocked
        self.isCompleted = isCompleted
        self.bestScore = bestScore
        self.stars = stars
    }
}

struct LeaderboardEntry: Identifiable, Codable {
    let id: UUID
    let playerName: String
    let score: Int
    let level: Int
    let date: Date
    
    init(id: UUID = UUID(), playerName: String, score: Int, level: Int, date: Date = Date()) {
        self.id = id
        self.playerName = playerName
        self.score = score
        self.level = level
        self.date = date
    }
}

