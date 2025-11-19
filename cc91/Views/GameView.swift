//
//  GameView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct GameView: View {
    let levelNumber: Int
    let gameService: GameService
    let leaderboardService: LeaderboardService
    let onNextLevel: (() -> Void)?
    
    @StateObject private var viewModel: GameViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showInstructions = false
    
    init(levelNumber: Int, gameService: GameService, leaderboardService: LeaderboardService, onNextLevel: (() -> Void)? = nil) {
        self.levelNumber = levelNumber
        self.gameService = gameService
        self.leaderboardService = leaderboardService
        self.onNextLevel = onNextLevel
        _viewModel = StateObject(wrappedValue: GameViewModel(gameService: gameService, leaderboardService: leaderboardService))
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                GameHeaderView(
                    levelNumber: levelNumber,
                    score: viewModel.score,
                    moves: viewModel.moves,
                    timeRemaining: viewModel.timeRemaining,
                    showTimer: viewModel.currentPuzzle?.timeLimit != nil,
                    levelHint: getLevelHint(for: levelNumber),
                    onBack: { dismiss() },
                    onReset: { viewModel.resetLevel() },
                    onHelp: { showInstructions = true }
                )
                
                // Game Board
                if let puzzle = viewModel.currentPuzzle {
                    GameBoardView(
                        puzzle: puzzle,
                        selectedPlanetId: viewModel.selectedPlanetId,
                        onPlanetTap: { planetId in
                            viewModel.selectPlanet(planetId)
                        },
                        onOrbitTap: { orbitNumber in
                            if let selectedId = viewModel.selectedPlanetId {
                                viewModel.movePlanetToOrbit(selectedId, newOrbit: orbitNumber)
                            }
                        }
                    )
                } else {
                    VStack {
                        ProgressView()
                        Text("Loading level \(levelNumber)...")
                            .font(.system(size: 17))
                            .foregroundColor(.black.opacity(0.6))
                            .padding(.top, 20)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            print("GameView appeared for level \(levelNumber)")
            viewModel.startLevel(levelNumber)
            
            // Show instructions on first level
            if levelNumber == 1 && !UserDefaults.standard.bool(forKey: "has_seen_game_instructions") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showInstructions = true
                    UserDefaults.standard.set(true, forKey: "has_seen_game_instructions")
                }
            }
        }
        .alert("Level Complete!", isPresented: $viewModel.showCompletionAlert) {
            if levelNumber < 50 {
                Button("Next Level") {
                    dismiss()
                    // Small delay to allow dismiss animation to complete
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onNextLevel?()
                    }
                }
                Button("Replay") {
                    viewModel.resetLevel()
                }
            } else {
                Button("Replay") {
                    viewModel.resetLevel()
                }
                Button("Back to Levels") {
                    dismiss()
                }
            }
            Button("Back to Menu") {
                dismiss()
            }
        } message: {
            if let puzzle = viewModel.currentPuzzle, puzzle.isCompleted {
                Text("🎉 Congratulations!\n\nScore: \(viewModel.score)\nMoves: \(viewModel.moves)\n⭐️ Stars: \(calculateDisplayStars())")
            } else {
                Text("Time's up!\n\nScore: \(viewModel.score)\nMoves: \(viewModel.moves)")
            }
        }
        .sheet(isPresented: $showInstructions) {
            GameInstructionsView()
        }
    }
    
    private func calculateDisplayStars() -> Int {
        guard let puzzle = viewModel.currentPuzzle else { return 0 }
        let idealMoves = puzzle.planets.count
        let moveRatio = Double(idealMoves) / Double(max(viewModel.moves, 1))
        
        if moveRatio >= 0.9 {
            return 3
        } else if moveRatio >= 0.6 {
            return 2
        } else if moveRatio >= 0.3 {
            return 1
        }
        return 0
    }
    
    private func getLevelHint(for level: Int) -> String? {
        switch level {
        case 1...5:
            return "🎯 Simple: Move planets one orbit"
        case 6...10:
            return "🔄 Reverse: Planets in reverse order"
        case 11...15:
            return "🔀 Swap: Exchange pairs of planets"
        case 16...20:
            return "📦 Cluster: Spread from outer orbits"
        case 21...30:
            return "💫 Scatter: Find the pattern"
        case 31...40:
            return "⚡️ Cascade: Chain reaction needed"
        default:
            return "🪞 Mirror: Reflect the positions"
        }
    }
}

struct GameHeaderView: View {
    let levelNumber: Int
    let score: Int
    let moves: Int
    let timeRemaining: TimeInterval
    let showTimer: Bool
    let levelHint: String?
    let onBack: () -> Void
    let onReset: () -> Void
    let onHelp: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "FF3C00"))
                        .frame(width: 44, height: 44)
                }
                
                Button(action: onHelp) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "FF3C00"))
                        .frame(width: 44, height: 44)
                }
                
                Spacer()
                
                VStack(spacing: 2) {
                    Text("Level \(levelNumber)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    if let hint = levelHint {
                        Text(hint)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "FF3C00").opacity(0.8))
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                Button(action: onReset) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "FF3C00"))
                        .frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            
            HStack(spacing: 20) {
                StatView(title: "Score", value: "\(score)")
                StatView(title: "Moves", value: "\(moves)")
                if showTimer {
                    StatView(title: "Time", value: timeString(from: timeRemaining))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .background(Color.white)
    }
    
    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct StatView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.black.opacity(0.6))
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(Color(hex: "FF3C00"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(hex: "FF3C00").opacity(0.1))
        )
    }
}

struct GameBoardView: View {
    let puzzle: Puzzle
    let selectedPlanetId: UUID?
    let onPlanetTap: (UUID) -> Void
    let onOrbitTap: (Int) -> Void
    
    @State private var rotationAngles: [UUID: Double] = [:]
    
    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            let maxRadius = min(centerX, centerY) - 60
            let orbitSpacing = maxRadius / CGFloat(puzzle.numberOfOrbits)
            
            ZStack {
                // Draw orbits
                ForEach(1...puzzle.numberOfOrbits, id: \.self) { orbitNumber in
                    let radius = CGFloat(orbitNumber) * orbitSpacing
                    
                    Circle()
                        .stroke(
                            orbitNumber <= puzzle.numberOfOrbits ? Color(hex: "FF3C00").opacity(0.3) : Color.black.opacity(0.1),
                            lineWidth: 2
                        )
                        .frame(width: radius * 2, height: radius * 2)
                        .onTapGesture {
                            onOrbitTap(orbitNumber)
                        }
                }
                
                // Draw planets
                ForEach(puzzle.planets) { planet in
                    let angle = rotationAngles[planet.id] ?? planet.angle
                    let radius = CGFloat(planet.currentOrbit) * orbitSpacing
                    let x = centerX + radius * CGFloat(cos(angle))
                    let y = centerY + radius * CGFloat(sin(angle))
                    
                    PlanetView(
                        planet: planet,
                        isSelected: selectedPlanetId == planet.id
                    )
                    .position(x: x, y: y)
                    .onTapGesture {
                        onPlanetTap(planet.id)
                    }
                }
                
                // Center sun
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [Color.yellow, Color.orange]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 25
                        )
                    )
                    .frame(width: 50, height: 50)
                    .position(x: centerX, y: centerY)
            }
        }
        .padding(40)
        .onAppear {
            startRotation()
        }
    }
    
    private func startRotation() {
        for planet in puzzle.planets {
            rotationAngles[planet.id] = planet.angle
        }
        
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            for planet in puzzle.planets {
                rotationAngles[planet.id, default: 0] += 0.01 * planet.rotationSpeed
            }
        }
    }
}

struct PlanetView: View {
    let planet: Planet
    let isSelected: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(planet.type.color)
                .frame(width: planet.type.size, height: planet.type.size)
            
            if planet.isCorrectlyPlaced {
                Circle()
                    .stroke(Color.green, lineWidth: 3)
                    .frame(width: planet.type.size + 8, height: planet.type.size + 8)
            }
            
            if isSelected {
                Circle()
                    .stroke(Color(hex: "FF3C00"), lineWidth: 3)
                    .frame(width: planet.type.size + 12, height: planet.type.size + 12)
            }
        }
    }
}

// MARK: - Game Instructions View
struct GameInstructionsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 60))
                                .foregroundColor(Color(hex: "FF3C00"))
                            
                            Text("How to Play")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("Master the orbit alignment mechanics")
                                .font(.system(size: 17))
                                .foregroundColor(.black.opacity(0.6))
                        }
                        .padding(.top, 20)
                        
                        // Game Goal
                        InfoCard(
                            icon: "target",
                            title: "Game Goal",
                            description: "Move all colored planets to their correct orbits around the sun. Match each planet to its target orbit shown by the orbital ring color.",
                            color: Color(hex: "FF3C00")
                        )
                        
                        // Step-by-step instructions
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Step-by-Step Guide")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 20)
                            
                            InstructionStep(
                                number: "1",
                                title: "Select a Planet",
                                description: "Tap on any colored planet orbiting the sun. A red outline will appear around the selected planet.",
                                icon: "hand.tap.fill"
                            )
                            
                            InstructionStep(
                                number: "2",
                                title: "Choose Target Orbit",
                                description: "Tap on any orbital ring (circle) to move your selected planet to that orbit.",
                                icon: "circle.dashed"
                            )
                            
                            InstructionStep(
                                number: "3",
                                title: "Match All Planets",
                                description: "When a planet reaches its correct orbit, it will glow green. Complete all planets to win!",
                                icon: "checkmark.circle.fill"
                            )
                            
                            InstructionStep(
                                number: "4",
                                title: "Optimize Moves",
                                description: "Try to complete levels with fewer moves for higher scores. Use reset button if you get stuck.",
                                icon: "star.fill"
                            )
                        }
                        
                        // Tips
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.orange)
                                Text("Pro Tips")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.black)
                            }
                            .padding(.horizontal, 20)
                            
                            VStack(spacing: 8) {
                                GameTipRow(icon: "arrow.triangle.2.circlepath", text: "Planets continue rotating - plan your moves!")
                                GameTipRow(icon: "target", text: "Green ring = correct position")
                                GameTipRow(icon: "minus.circle", text: "Fewer moves = higher score")
                                GameTipRow(icon: "clock", text: "Some levels have time limits - be quick!")
                            }
                        }
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.orange.opacity(0.1))
                        )
                        .padding(.horizontal, 20)
                        
                        // Got it button
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Got It! Let's Play")
                                .font(.system(size: 20, weight: .bold))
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
            .navigationTitle("Instructions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "FF3C00"))
                }
            }
        }
    }
}

struct InstructionStep: View {
    let number: String
    let title: String
    let description: String
    let icon: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(hex: "FF3C00"))
                    .frame(width: 44, height: 44)
                
                Text(number)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "FF3C00"))
                    
                    Text(title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.black)
                }
                
                Text(description)
                    .font(.system(size: 15))
                    .foregroundColor(.black.opacity(0.7))
                    .lineSpacing(4)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.03))
        )
        .padding(.horizontal, 20)
    }
}

struct GameTipRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "FF3C00"))
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.black.opacity(0.8))
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}

