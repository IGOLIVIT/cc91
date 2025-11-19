//
//  GameViewModel.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var currentPuzzle: Puzzle?
    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var timeRemaining: TimeInterval = 0
    @Published var isGameActive: Bool = false
    @Published var showCompletionAlert: Bool = false
    @Published var selectedPlanetId: UUID?
    
    private var timer: AnyCancellable?
    private let gameService: GameService
    private let leaderboardService: LeaderboardService
    
    init(gameService: GameService, leaderboardService: LeaderboardService) {
        self.gameService = gameService
        self.leaderboardService = leaderboardService
    }
    
    func startLevel(_ levelNumber: Int) {
        currentPuzzle = gameService.generatePuzzle(for: levelNumber)
        score = 0
        moves = 0
        isGameActive = true
        showCompletionAlert = false
        selectedPlanetId = nil
        
        if let timeLimit = currentPuzzle?.timeLimit {
            timeRemaining = timeLimit
            startTimer()
        }
    }
    
    func movePlanetToOrbit(_ planetId: UUID, newOrbit: Int) {
        guard var puzzle = currentPuzzle,
              let planetIndex = puzzle.planets.firstIndex(where: { $0.id == planetId }) else {
            return
        }
        
        puzzle.planets[planetIndex].currentOrbit = newOrbit
        moves += 1
        
        // Calculate score based on correct placement
        let wasCorrect = currentPuzzle?.planets[planetIndex].isCorrectlyPlaced ?? false
        let isCorrect = puzzle.planets[planetIndex].isCorrectlyPlaced
        
        if isCorrect && !wasCorrect {
            score += 100
        } else if !isCorrect && wasCorrect {
            score = max(0, score - 50)
        }
        
        currentPuzzle = puzzle
        
        checkCompletion()
    }
    
    func selectPlanet(_ planetId: UUID?) {
        selectedPlanetId = planetId
    }
    
    private func checkCompletion() {
        guard let puzzle = currentPuzzle, puzzle.isCompleted else {
            return
        }
        
        isGameActive = false
        timer?.cancel()
        
        // Calculate bonus for time and moves
        let moveBonus = max(0, 500 - (moves * 10))
        let timeBonus = currentPuzzle?.timeLimit != nil ? Int(timeRemaining * 2) : 0
        score += moveBonus + timeBonus
        
        // Calculate stars
        let stars = calculateStars()
        
        // Save completion
        gameService.completeLevel(puzzle.levelNumber, score: score, stars: stars)
        
        // Add to leaderboard
        if let playerName = UserDefaults.standard.string(forKey: "player_name"), !playerName.isEmpty {
            leaderboardService.addEntry(playerName: playerName, score: score, level: puzzle.levelNumber)
        }
        
        showCompletionAlert = true
    }
    
    private func calculateStars() -> Int {
        guard let puzzle = currentPuzzle else { return 0 }
        
        let idealMoves = puzzle.planets.count
        let moveRatio = Double(idealMoves) / Double(max(moves, 1))
        
        if moveRatio >= 0.9 {
            return 3
        } else if moveRatio >= 0.6 {
            return 2
        } else if moveRatio >= 0.3 {
            return 1
        }
        return 0
    }
    
    private func startTimer() {
        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.timeUp()
                }
            }
    }
    
    private func timeUp() {
        timer?.cancel()
        isGameActive = false
        showCompletionAlert = true
    }
    
    func resetLevel() {
        if let levelNumber = currentPuzzle?.levelNumber {
            startLevel(levelNumber)
        }
    }
}

