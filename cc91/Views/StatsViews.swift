//
//  StatsDetailView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct StatsDetailView: View {
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    Text("Подробная статистика")
                        .font(.system(size: 24, weight: .bold))
                        .padding(.top, 20)
                    
                    Text("Здесь будет отображаться детальная статистика вашей игры")
                        .font(.system(size: 15))
                        .foregroundColor(.black.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            }
        }
        .navigationTitle("Статистика")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AchievementsView: View {
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    Text("Достижения")
                        .font(.system(size: 24, weight: .bold))
                        .padding(.top, 20)
                    
                    Text("Здесь будут отображаться ваши достижения")
                        .font(.system(size: 15))
                        .foregroundColor(.black.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            }
        }
        .navigationTitle("Достижения")
        .navigationBarTitleDisplayMode(.inline)
    }
}

