//
//  SettingsViewModel.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @AppStorage("player_name") var playerName: String = "Player"
    @AppStorage("sound_enabled") var soundEnabled: Bool = true
    @AppStorage("haptic_feedback") var hapticFeedback: Bool = true
    @AppStorage("show_timer") var showTimer: Bool = true
    
    @Published var showResetAlert: Bool = false
    @Published var showNameChangeAlert: Bool = false
    @Published var tempPlayerName: String = ""
    
    private let gameService: GameService
    private let leaderboardService: LeaderboardService
    
    init(gameService: GameService, leaderboardService: LeaderboardService) {
        self.gameService = gameService
        self.leaderboardService = leaderboardService
        self.tempPlayerName = playerName
    }
    
    func resetProgress() {
        gameService.resetProgress()
        leaderboardService.clearLeaderboard()
        showResetAlert = false
    }
    
    func updatePlayerName() {
        if !tempPlayerName.isEmpty {
            playerName = tempPlayerName
        }
        showNameChangeAlert = false
    }
    
    func triggerHaptic() {
        if hapticFeedback {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }
    }
}

