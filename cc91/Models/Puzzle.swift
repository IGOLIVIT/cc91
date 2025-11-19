//
//  Puzzle.swift
//  cc91
//
//  Created on 2025-11-17.
//

import Foundation

struct Puzzle: Identifiable, Codable {
    let id: UUID
    let levelNumber: Int
    var planets: [Planet]
    let numberOfOrbits: Int
    let timeLimit: TimeInterval?
    let difficulty: Difficulty
    
    init(id: UUID = UUID(), levelNumber: Int, planets: [Planet], numberOfOrbits: Int, timeLimit: TimeInterval? = nil, difficulty: Difficulty = .easy) {
        self.id = id
        self.levelNumber = levelNumber
        self.planets = planets
        self.numberOfOrbits = numberOfOrbits
        self.timeLimit = timeLimit
        self.difficulty = difficulty
    }
    
    var isCompleted: Bool {
        return planets.allSatisfy { $0.isCorrectlyPlaced }
    }
    
    var correctlyPlacedCount: Int {
        return planets.filter { $0.isCorrectlyPlaced }.count
    }
    
    enum Difficulty: String, Codable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        case expert = "Expert"
    }
}

