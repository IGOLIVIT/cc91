//
//  OnboardingViewModel.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    @AppStorage("has_completed_onboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("player_name") var playerName: String = ""
    
    @Published var currentPage: Int = 0
    @Published var showNameInput: Bool = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to Orbit Puzzler",
            description: "Navigate through the universe by aligning planets in their correct orbits. Each level presents a unique challenge that will test your spatial reasoning.",
            systemImage: "sparkles"
        ),
        OnboardingPage(
            title: "Master the Mechanics",
            description: "Tap a planet to select it, then tap an orbit to move it. Planets rotate continuously, adding an extra layer of challenge to your puzzle-solving.",
            systemImage: "arrow.triangle.2.circlepath"
        ),
        OnboardingPage(
            title: "Compete and Conquer",
            description: "Track your progress, earn stars, and compete on the leaderboard. The fewer moves you make, the higher your score!",
            systemImage: "star.fill"
        )
    ]
    
    func nextPage() {
        if currentPage < pages.count - 1 {
            currentPage += 1
        } else {
            showNameInput = true
        }
    }
    
    func previousPage() {
        if currentPage > 0 {
            currentPage -= 1
        }
    }
    
    func completeOnboarding() {
        if playerName.isEmpty {
            playerName = "Player"
        }
        hasCompletedOnboarding = true
    }
}

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let systemImage: String
}

