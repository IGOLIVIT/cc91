//
//  LevelSelectionView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct LevelSelectionView: View {
    @ObservedObject var gameService: GameService
    @ObservedObject var leaderboardService: LeaderboardService
    @State private var selectedLevel: Int?
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(gameService.levels) { level in
                        LevelButton(level: level) {
                            print("Level \(level.levelNumber) button tapped")
                            selectedLevel = level.levelNumber
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Select Level")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: Binding(
            get: { selectedLevel.map { LevelItem(number: $0) } },
            set: { selectedLevel = $0?.number }
        )) { levelItem in
            GameView(
                levelNumber: levelItem.number,
                gameService: gameService,
                leaderboardService: leaderboardService,
                onNextLevel: {
                    // Open next level
                    let nextLevel = levelItem.number + 1
                    if nextLevel <= 50 {
                        selectedLevel = nextLevel
                    } else {
                        selectedLevel = nil
                    }
                }
            )
        }
    }
}

struct LevelItem: Identifiable {
    let id = UUID()
    let number: Int
}

struct LevelButton: View {
    let level: GameLevel
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            if level.isUnlocked {
                action()
            }
        }) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(level.isUnlocked ? Color(hex: "FF3C00") : Color.black.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    if level.isUnlocked {
                        Text("\(level.levelNumber)")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.black.opacity(0.3))
                    }
                }
                
                if level.isCompleted {
                    HStack(spacing: 2) {
                        ForEach(0..<3) { index in
                            Image(systemName: index < level.stars ? "star.fill" : "star")
                                .font(.system(size: 10))
                                .foregroundColor(Color.yellow)
                        }
                    }
                } else {
                    Text(" ")
                        .font(.system(size: 10))
                }
            }
        }
        .disabled(!level.isUnlocked)
    }
}

