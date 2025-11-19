//
//  TimeAttackView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct TimeAttackView: View {
    let gameService: GameService
    let leaderboardService: LeaderboardService
    
    @State private var selectedDifficulty: TimeAttackDifficulty = .easy
    @State private var showGame = false
    @State private var bestTimes: [TimeAttackDifficulty: TimeInterval] = [:]
    @State private var totalCompleted = 0
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "timer")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "FF3C00"))
                        
                        Text("Time Attack")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("Solve puzzles against the clock!")
                            .font(.system(size: 17))
                            .foregroundColor(.black.opacity(0.6))
                    }
                    .padding(.top, 20)
                    
                            // Game Mode Info
                            InfoCard(
                                icon: "bolt.fill",
                                title: "How Time Attack Works",
                                description: "Solve 5 puzzle levels in a row as fast as you can! Select a planet by tapping it, then tap an orbit to move it there. Green glow means correct position. Complete all 5 levels to set your record time!",
                                color: Color(hex: "FF3C00")
                            )
                    
                    // Stats Overview
                    HStack(spacing: 12) {
                        TimeStatCard(
                            icon: "checkmark.circle.fill",
                            title: "Completed",
                            value: "\(totalCompleted)",
                            color: .green
                        )
                        
                        TimeStatCard(
                            icon: "clock.fill",
                            title: "Best Time",
                            value: formatTime(bestTimes[selectedDifficulty] ?? 0),
                            color: Color(hex: "FF3C00")
                        )
                        
                        TimeStatCard(
                            icon: "star.fill",
                            title: "Rating",
                            value: "\(calculateRating())",
                            color: .orange
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Difficulty Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Difficulty")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            ForEach(TimeAttackDifficulty.allCases, id: \.self) { difficulty in
                                DifficultyCard(
                                    difficulty: difficulty,
                                    isSelected: selectedDifficulty == difficulty,
                                    bestTime: bestTimes[difficulty],
                                    action: {
                                        selectedDifficulty = difficulty
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                            // How to Play
                            VStack(alignment: .leading, spacing: 12) {
                                Text("How to Play")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.black)
                                
                                RuleRow(icon: "1.circle.fill", text: "Tap a planet to select it (red outline)")
                                RuleRow(icon: "2.circle.fill", text: "Tap orbit ring to move planet there")
                                RuleRow(icon: "3.circle.fill", text: "Green glow = planet in correct orbit")
                                RuleRow(icon: "4.circle.fill", text: "Complete 5 levels as fast as possible")
                            }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.black.opacity(0.03))
                    )
                    .padding(.horizontal, 20)
                    
                    // Rewards Info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Rewards")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        HStack(spacing: 8) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("Bronze: < 5 minutes")
                                .font(.system(size: 15))
                                .foregroundColor(.black.opacity(0.7))
                        }
                        
                        HStack(spacing: 8) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.gray)
                            Text("Silver: < 3 minutes")
                                .font(.system(size: 15))
                                .foregroundColor(.black.opacity(0.7))
                        }
                        
                        HStack(spacing: 8) {
                            Image(systemName: "star.fill")
                                .foregroundColor(Color(hex: "FF3C00"))
                            Text("Gold: < 2 minutes")
                                .font(.system(size: 15))
                                .foregroundColor(.black.opacity(0.7))
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.yellow.opacity(0.1))
                    )
                    .padding(.horizontal, 20)
                    
                    // Start Button
                    Button(action: {
                        showGame = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 20, weight: .bold))
                            
                            Text("Start Time Attack")
                                .font(.system(size: 20, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color(hex: "FF3C00"))
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Time Attack")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadStats()
        }
        .sheet(isPresented: $showGame) {
            TimeAttackGameView(
                difficulty: selectedDifficulty,
                gameService: gameService,
                leaderboardService: leaderboardService
            )
        }
    }
    
    private func loadStats() {
        for difficulty in TimeAttackDifficulty.allCases {
            let time = UserDefaults.standard.double(forKey: "time_attack_\(difficulty.rawValue)")
            if time > 0 {
                bestTimes[difficulty] = time
            }
        }
        totalCompleted = UserDefaults.standard.integer(forKey: "time_attack_completed")
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        if time == 0 { return "--:--" }
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private func calculateRating() -> Int {
        return totalCompleted * 10 + bestTimes.values.count * 50
    }
}

enum TimeAttackDifficulty: String, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var puzzleCount: Int {
        switch self {
        case .easy: return 3
        case .medium: return 5
        case .hard: return 7
        }
    }
    
    var description: String {
        switch self {
        case .easy: return "\(puzzleCount) puzzles • 3 planets"
        case .medium: return "\(puzzleCount) puzzles • 4 planets"
        case .hard: return "\(puzzleCount) puzzles • 5+ planets"
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}

struct TimeStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.black.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct DifficultyCard: View {
    let difficulty: TimeAttackDifficulty
    let isSelected: Bool
    let bestTime: TimeInterval?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? difficulty.color : .gray)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.rawValue)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text(difficulty.description)
                        .font(.system(size: 13))
                        .foregroundColor(.black.opacity(0.6))
                }
                
                Spacer()
                
                if let time = bestTime {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(formatTime(time))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(difficulty.color)
                        Text("Record")
                            .font(.system(size: 11))
                            .foregroundColor(.black.opacity(0.6))
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? difficulty.color.opacity(0.1) : Color.black.opacity(0.03))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? difficulty.color : Color.clear, lineWidth: 2)
            )
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct TimeAttackGameView: View {
    let difficulty: TimeAttackDifficulty
    let gameService: GameService
    let leaderboardService: LeaderboardService
    
    @Environment(\.dismiss) var dismiss
    @State private var currentPuzzleIndex = 0
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var isCompleted = false
    @State private var completedPuzzles: [Int] = []
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header with timer
                TimeAttackHeaderView(
                    difficulty: difficulty,
                    currentPuzzle: currentPuzzleIndex + 1,
                    totalPuzzles: difficulty.puzzleCount,
                    elapsedTime: elapsedTime,
                    onClose: {
                        dismiss()
                    }
                )
                
                // Game View
                if currentPuzzleIndex < difficulty.puzzleCount && !isCompleted {
                    GameView(
                        levelNumber: getLevelForPuzzle(currentPuzzleIndex),
                        gameService: gameService,
                        leaderboardService: leaderboardService,
                        onNextLevel: {
                            // Move to next puzzle
                            currentPuzzleIndex += 1
                            
                            // Check if all puzzles completed
                            if currentPuzzleIndex >= difficulty.puzzleCount {
                                completeTimeAttack()
                            }
                        }
                    )
                } else if isCompleted {
                    TimeAttackCompletionView(
                        difficulty: difficulty,
                        completedPuzzles: completedPuzzles.count,
                        totalTime: elapsedTime,
                        onRestart: {
                            restartTimeAttack()
                        },
                        onClose: {
                            dismiss()
                        }
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private func getLevelForPuzzle(_ index: Int) -> Int {
        // Generate different levels based on difficulty
        switch difficulty {
        case .easy:
            return (index * 3) + 1  // Levels 1, 4, 7
        case .medium:
            return (index * 5) + 5  // Levels 5, 10, 15, 20, 25
        case .hard:
            return (index * 7) + 10 // Levels 10, 17, 24, 31, 38, 45
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if !isCompleted {
                elapsedTime += 0.1
            }
        }
    }
    
    private func completeTimeAttack() {
        isCompleted = true
        timer?.invalidate()
        
        // Save best time
        let key = "time_attack_\(difficulty.rawValue)"
        let currentBest = UserDefaults.standard.double(forKey: key)
        if currentBest == 0 || elapsedTime < currentBest {
            UserDefaults.standard.set(elapsedTime, forKey: key)
        }
        
        // Increment completed count
        let completed = UserDefaults.standard.integer(forKey: "time_attack_completed")
        UserDefaults.standard.set(completed + 1, forKey: "time_attack_completed")
    }
    
    private func restartTimeAttack() {
        currentPuzzleIndex = 0
        elapsedTime = 0
        isCompleted = false
        completedPuzzles = []
        startTimer()
    }
}

struct TimeAttackHeaderView: View {
    let difficulty: TimeAttackDifficulty
    let currentPuzzle: Int
    let totalPuzzles: Int
    let elapsedTime: TimeInterval
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "FF3C00"))
                        .frame(width: 44, height: 44)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Time Attack - \(difficulty.rawValue)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Puzzle \(currentPuzzle) / \(totalPuzzles)")
                        .font(.system(size: 13))
                        .foregroundColor(.black.opacity(0.6))
                }
                
                Spacer()
                
                // Timer
                Text(formatTime(elapsedTime))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "FF3C00"))
                    .frame(width: 100)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.black.opacity(0.1))
                        .frame(height: 4)
                    
                    Rectangle()
                        .fill(Color(hex: "FF3C00"))
                        .frame(width: geometry.size.width * CGFloat(currentPuzzle) / CGFloat(totalPuzzles), height: 4)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .background(Color.white)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct TimeAttackCompletionView: View {
    let difficulty: TimeAttackDifficulty
    let completedPuzzles: Int
    let totalTime: TimeInterval
    let onRestart: () -> Void
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Trophy icon
            Image(systemName: medalIcon)
                .font(.system(size: 100))
                .foregroundColor(medalColor)
            
            VStack(spacing: 12) {
                Text("Time Attack Complete!")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                
                Text(difficulty.rawValue + " Mode")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(difficulty.color)
            }
            
            // Stats
            VStack(spacing: 16) {
                HStack(spacing: 40) {
                    VStack(spacing: 4) {
                        Text("Final Time")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.black.opacity(0.6))
                        Text(formatTime(totalTime))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color(hex: "FF3C00"))
                    }
                    
                    VStack(spacing: 4) {
                        Text("Puzzles")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.black.opacity(0.6))
                        Text("\(completedPuzzles)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.green)
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.03))
                )
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Buttons
            VStack(spacing: 12) {
                Button(action: onRestart) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 20, weight: .bold))
                        Text("Try Again")
                            .font(.system(size: 20, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(hex: "FF3C00"))
                    )
                }
                
                Button(action: onClose) {
                    Text("Back to Menu")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "FF3C00"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color(hex: "FF3C00"), lineWidth: 2)
                        )
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    private var medalIcon: String {
        if totalTime < 120 {
            return "medal.fill"
        } else if totalTime < 180 {
            return "star.circle.fill"
        } else {
            return "trophy.fill"
        }
    }
    
    private var medalColor: Color {
        if totalTime < 120 {
            return Color(hex: "FF3C00") // Gold
        } else if totalTime < 180 {
            return .gray // Silver
        } else {
            return Color(red: 0.8, green: 0.5, blue: 0.2) // Bronze
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
