//
//  DailyChallengeView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct DailyChallengeView: View {
    let gameService: GameService
    let leaderboardService: LeaderboardService
    
    @State private var showGame = false
    @State private var todaysSeed: Int = 0
    @State private var completedToday = false
    @State private var todaysScore = 0
    @State private var globalRank = 0
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "FF3C00"))
                        
                        Text("Daily Challenge")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("A new level every day!")
                            .font(.system(size: 17))
                            .foregroundColor(.black.opacity(0.6))
                    }
                    .padding(.top, 20)
                    
                    // Challenge Info
                    VStack(spacing: 16) {
                        InfoCard(
                            icon: "sparkles",
                            title: "What is Daily Challenge?",
                            description: "Every day you get one special puzzle level. Your goal is to solve it using the fewest moves possible. Tap a planet to select it, then tap an orbit ring to move it there. Match all planets to their target orbits (shown in green when correct).",
                            color: Color(hex: "FF3C00")
                        )
                        
                        // Today's Level Info
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Today's Level")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.black.opacity(0.6))
                                Text("Level \(todaysSeed)")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(Color(hex: "FF3C00"))
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Pattern")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.black.opacity(0.6))
                                Text(getLevelPattern(todaysSeed))
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue.opacity(0.1))
                        )
                        .padding(.horizontal, 20)
                        
                        if completedToday {
                            VStack(spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Your Score")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(.black.opacity(0.6))
                                        Text("\(todaysScore) points")
                                            .font(.system(size: 24, weight: .bold))
                                            .foregroundColor(Color(hex: "FF3C00"))
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("Global Rank")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(.black.opacity(0.6))
                                        Text("#\(globalRank)")
                                            .font(.system(size: 24, weight: .bold))
                                            .foregroundColor(.green)
                                    }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.green.opacity(0.1))
                                )
                                
                                Text("✅ You completed today's challenge!")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.green)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Stats
                        HStack(spacing: 12) {
                            MiniStatCard(
                                icon: "flame.fill",
                                title: "Streak",
                                value: "7 days",
                                color: .orange
                            )
                            
                            MiniStatCard(
                                icon: "trophy.fill",
                                title: "Best Score",
                                value: "850",
                                color: Color(hex: "FF3C00")
                            )
                            
                            MiniStatCard(
                                icon: "person.3.fill",
                                title: "Players",
                                value: "2.4K",
                                color: .blue
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Rules
                    VStack(alignment: .leading, spacing: 12) {
                        Text("How to Play")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        RuleRow(icon: "1.circle.fill", text: "Tap any planet to select it (red outline)")
                        RuleRow(icon: "2.circle.fill", text: "Tap an orbit ring to move the planet there")
                        RuleRow(icon: "3.circle.fill", text: "Green glow = correct position")
                        RuleRow(icon: "4.circle.fill", text: "Solve with fewer moves for higher score")
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.black.opacity(0.03))
                    )
                    .padding(.horizontal, 20)
                    
                    // Play Button
                    Button(action: {
                        showGame = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: completedToday ? "arrow.clockwise" : "play.fill")
                                .font(.system(size: 20, weight: .bold))
                            
                            Text(completedToday ? "Play Again" : "Start Challenge")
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
        .navigationTitle("Daily Challenge")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadDailyChallenge()
        }
        .sheet(isPresented: $showGame) {
            GameView(
                levelNumber: todaysSeed,
                gameService: gameService,
                leaderboardService: leaderboardService
            )
        }
    }
    
    private func loadDailyChallenge() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let daysSince1970 = Int(today.timeIntervalSince1970 / 86400)
        
        // Используем модуль для получения уровня от 1 до 50
        todaysSeed = (daysSince1970 % 50) + 1
        
        // Check if completed
        if let lastCompleted = UserDefaults.standard.object(forKey: "last_daily_challenge") as? Date {
            completedToday = calendar.isDateInToday(lastCompleted)
        }
        
        todaysScore = UserDefaults.standard.integer(forKey: "daily_score_\(todaysSeed)")
        globalRank = Int.random(in: 1...100)
    }
    
    private func getLevelPattern(_ level: Int) -> String {
        switch level {
        case 1...5: return "🎯 Simple"
        case 6...10: return "🔄 Reverse"
        case 11...15: return "🔀 Swap"
        case 16...20: return "📦 Cluster"
        case 21...30: return "💫 Scatter"
        case 31...40: return "⚡️ Cascade"
        default: return "🪞 Mirror"
        }
    }
}

struct InfoCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(color.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.black)
                
                Text(description)
                    .font(.system(size: 15))
                    .foregroundColor(.black.opacity(0.7))
                    .lineSpacing(4)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
}

struct MiniStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
            
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.black.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.03))
        )
    }
}

struct RuleRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "FF3C00"))
                .frame(width: 28)
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.black)
            
            Spacer()
        }
    }
}

