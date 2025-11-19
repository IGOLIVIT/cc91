//
//  LeaderboardView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct LeaderboardView: View {
    @ObservedObject var leaderboardService: LeaderboardService
    @State private var selectedTab: StatTab = .personal
    
    enum StatTab: String, CaseIterable {
        case personal = "Personal"
        case records = "Records"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 60))
                                .foregroundColor(Color(hex: "FF3C00"))
                            
                            Text("Your Progress")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("Track your achievements and scores")
                                .font(.system(size: 15))
                                .foregroundColor(.black.opacity(0.6))
                        }
                        .padding(.top, 20)
                        
                        // Tab Picker
                        Picker("Stats", selection: $selectedTab) {
                            ForEach(StatTab.allCases, id: \.self) { tab in
                                Text(tab.rawValue).tag(tab)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 20)
                        
                        if selectedTab == .personal {
                            PersonalStatsView()
                        } else {
                            PersonalRecordsView(entries: leaderboardService.entries)
                        }
                    }
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct PersonalStatsView: View {
    var body: some View {
        VStack(spacing: 20) {
            // Overall Stats
            VStack(spacing: 16) {
                Text("Overall Statistics")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                
                VStack(spacing: 12) {
                    StatProgressRow(
                        icon: "checkmark.circle.fill",
                        title: "Completion Rate",
                        value: "0%",
                        total: "0/50 levels",
                        color: .green
                    )
                    
                    StatProgressRow(
                        icon: "star.fill",
                        title: "Stars Collected",
                        value: "0%",
                        total: "0/150 stars",
                        color: .yellow
                    )
                    
                    StatProgressRow(
                        icon: "flame.fill",
                        title: "Perfect Scores",
                        value: "0",
                        total: "3-star completions",
                        color: .orange
                    )
                }
                .padding(.horizontal, 20)
            }
            
            // Game Modes Progress
            VStack(spacing: 16) {
                Text("Game Modes Progress")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                
                VStack(spacing: 12) {
                    GameModeProgressCard(
                        icon: "gamecontroller.fill",
                        title: "Classic Mode",
                        completed: "0/50",
                        bestScore: "0",
                        color: Color(hex: "FF3C00")
                    )
                    
                    GameModeProgressCard(
                        icon: "calendar.badge.clock",
                        title: "Daily Challenge",
                        completed: "0 days",
                        bestScore: "Best: 0",
                        color: .blue
                    )
                    
                    GameModeProgressCard(
                        icon: "timer",
                        title: "Time Attack",
                        completed: "0 runs",
                        bestScore: "Best: --:--",
                        color: .purple
                    )
                }
                .padding(.horizontal, 20)
            }
            
            // Fun Facts
            VStack(alignment: .leading, spacing: 12) {
                Text("Fun Facts")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                
                FunFactRow(icon: "hand.point.up.fill", text: "Total moves made: 0")
                FunFactRow(icon: "clock.fill", text: "Total playtime: 0 minutes")
                FunFactRow(icon: "trophy.fill", text: "Highest score: 0 points")
                FunFactRow(icon: "target", text: "Average stars: 0.0 per level")
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.blue.opacity(0.1))
            )
            .padding(.horizontal, 20)
            
            Spacer(minLength: 40)
        }
    }
}

struct PersonalRecordsView: View {
    let entries: [LeaderboardEntry]
    
    var body: some View {
        VStack(spacing: 20) {
            if entries.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "FF3C00").opacity(0.3))
                    
                    Text("No Records Yet")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Complete levels to build your personal record history")
                        .font(.system(size: 15))
                        .foregroundColor(.black.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxHeight: .infinity)
                .padding(.top, 60)
            } else {
                VStack(spacing: 16) {
                    Text("Your Best Scores")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    Text("Personal records from completed levels")
                        .font(.system(size: 13))
                        .foregroundColor(.black.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    LazyVStack(spacing: 12) {
                        ForEach(Array(entries.prefix(20).enumerated()), id: \.element.id) { index, entry in
                            PersonalRecordRow(entry: entry, index: index)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            
            Spacer(minLength: 40)
        }
    }
}

struct StatProgressRow: View {
    let icon: String
    let title: String
    let value: String
    let total: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(total)
                    .font(.system(size: 13))
                    .foregroundColor(.black.opacity(0.6))
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct GameModeProgressCard: View {
    let icon: String
    let title: String
    let completed: String
    let bestScore: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.15))
                )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.black)
                
                Text(completed)
                    .font(.system(size: 14))
                    .foregroundColor(.black.opacity(0.7))
                
                Text(bestScore)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(color)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

struct FunFactRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.blue)
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.black.opacity(0.8))
            
            Spacer()
        }
    }
}

struct PersonalRecordRow: View {
    let entry: LeaderboardEntry
    let index: Int
    
    var body: some View {
        HStack(spacing: 16) {
            Text("#\(index + 1)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black.opacity(0.6))
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Level \(entry.level)")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(formattedDate(entry.date))
                    .font(.system(size: 13))
                    .foregroundColor(.black.opacity(0.6))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "FF3C00"))
                
                Text("points")
                    .font(.system(size: 11))
                    .foregroundColor(.black.opacity(0.6))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.03))
        )
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}


