//
//  ContentView.swift
//  cc91
//
//  Created by IGOR on 17/11/2025.
//

import SwiftUI
import Foundation

struct ContentView: View {
    
    @StateObject private var onboardingViewModel = OnboardingViewModel()
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                ProgressView()
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    if onboardingViewModel.hasCompletedOnboarding {
                        MainTabView()
                    } else {
                        OnboardingView()
                            .environmentObject(onboardingViewModel)
                    }
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            makeServerRequest()
        }
    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = false
            self.isFetched = true
            return
        }
        
        print("🚀 Making request to: \(url.absoluteString)")
        print("🏠 Host: \(url.host ?? "unknown")")
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Добавляем заголовки для имитации браузера
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("ru-RU,ru;q=0.9,en;q=0.8", forHTTPHeaderField: "Accept-Language")
        request.setValue("gzip, deflate, br", forHTTPHeaderField: "Accept-Encoding")
        
        print("📤 Request Headers: \(request.allHTTPHeaderFields ?? [:])")
        
        // Создаем URLSession без автоматических редиректов
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: RedirectHandler(), delegateQueue: nil)
        
        session.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                // Если есть любая ошибка (включая SSL) - блокируем
                if let error = error {
                    print("❌ Network error: \(error.localizedDescription)")
                    print("Server unavailable, showing block")
                    self.isBlock = true
                    self.isFetched = true
                    return
                }
                
                // Если получили ответ от сервера
                if let httpResponse = response as? HTTPURLResponse {
                    
                    print("📡 HTTP Status Code: \(httpResponse.statusCode)")
                    print("📋 Response Headers: \(httpResponse.allHeaderFields)")
                    
                    // Логируем тело ответа для диагностики
                    if let data = data, let responseBody = String(data: data, encoding: .utf8) {
                        print("📄 Response Body: \(responseBody.prefix(500))") // Первые 500 символов
                    }
                    
                    if httpResponse.statusCode == 200 {
                        // Проверяем, есть ли контент в ответе
                        let contentLength = httpResponse.value(forHTTPHeaderField: "Content-Length") ?? "0"
                        let hasContent = data?.count ?? 0 > 0
                        
                        if contentLength == "0" || !hasContent {
                            // Пустой ответ = "do nothing" от Keitaro
                            print("🚫 Empty response (do nothing): Showing block")
                            self.isBlock = true
                            self.isFetched = true
                        } else {
                            // Есть контент = успех
                            print("✅ Success with content: Showing WebView")
                            self.isBlock = false
                            self.isFetched = true
                        }
                        
                    } else if httpResponse.statusCode >= 300 && httpResponse.statusCode < 400 {
                        // Редиректы = успех (есть оффер)
                        print("✅ Redirect (code \(httpResponse.statusCode)): Showing WebView")
                        self.isBlock = false
                        self.isFetched = true
                        
                    } else {
                        // 404, 403, 500 и т.д. - блокируем
                        print("🚫 Error code \(httpResponse.statusCode): Showing block")
                        self.isBlock = true
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // Нет HTTP ответа - блокируем
                    print("❌ No HTTP response: Showing block")
                    self.isBlock = true
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
}

struct MainTabView: View {
    @StateObject private var gameService = GameService()
    @StateObject private var leaderboardService = LeaderboardService()
    @StateObject private var settingsViewModel: SettingsViewModel
    
    init() {
        let tempGameService = GameService()
        let tempLeaderboardService = LeaderboardService()
        _gameService = StateObject(wrappedValue: tempGameService)
        _leaderboardService = StateObject(wrappedValue: tempLeaderboardService)
        _settingsViewModel = StateObject(wrappedValue: SettingsViewModel(gameService: tempGameService, leaderboardService: tempLeaderboardService))
    }
    
    var body: some View {
        TabView {
            NavigationView {
                HomeView(gameService: gameService, leaderboardService: leaderboardService)
            }
            .tabItem {
                Label("Play", systemImage: "play.circle.fill")
            }
            
            LeaderboardView(leaderboardService: leaderboardService)
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }
            
            SettingsView(viewModel: settingsViewModel)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(Color(hex: "FF3C00"))
    }
}

struct HomeView: View {
    @ObservedObject var gameService: GameService
    @ObservedObject var leaderboardService: LeaderboardService
    @State private var showLevelSelection = false
    @State private var showInstructions = false
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Title
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "FF3C00"))
                        
                        Text("Orbit Puzzler")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("Align the planets, master the orbits")
                            .font(.system(size: 15))
                            .foregroundColor(.black.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        // How to Play button
                        Button(action: {
                            showInstructions = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "questionmark.circle.fill")
                                    .font(.system(size: 14))
                                Text("How to Play")
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .foregroundColor(Color(hex: "FF3C00"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(hex: "FF3C00").opacity(0.1))
                            )
                        }
                        .padding(.top, 8)
                    }
                    .padding(.top, 20)
                    
                    // Game Modes
                    VStack(spacing: 12) {
                        Text("Game Modes")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                        
                        // Classic Mode
                        NavigationLink(destination: LevelSelectionView(gameService: gameService, leaderboardService: leaderboardService)) {
                            GameModeCard(
                                icon: "gamecontroller.fill",
                                title: "Classic Mode",
                                description: "50 levels with increasing difficulty",
                                progress: "\(gameService.levels.filter { $0.isCompleted }.count)/50",
                                color: Color(hex: "FF3C00"),
                                badge: "Main"
                            )
                        }
                        
                        // Daily Challenge
                        NavigationLink(destination: DailyChallengeView(gameService: gameService, leaderboardService: leaderboardService)) {
                            GameModeCard(
                                icon: "calendar.badge.clock",
                                title: "Daily Challenge",
                                description: "New puzzle every day",
                                progress: "Today",
                                color: .blue,
                                badge: "New"
                            )
                        }
                        
                        // Time Attack
                        NavigationLink(destination: TimeAttackView(gameService: gameService, leaderboardService: leaderboardService)) {
                            GameModeCard(
                                icon: "timer",
                                title: "Time Attack",
                                description: "Solve puzzles against the clock",
                                progress: "5 levels",
                                color: .purple,
                                badge: "New"
                            )
                        }
                    }
                    
                    // Stats
                    VStack(spacing: 16) {
                        Text("Your Statistics")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                DetailedStatCard(
                                    title: "Levels Completed",
                                    value: "\(gameService.levels.filter { $0.isCompleted }.count)",
                                    total: "50",
                                    icon: "checkmark.circle.fill",
                                    color: .green
                                )
                                
                                DetailedStatCard(
                                    title: "Total Stars",
                                    value: "\(gameService.levels.reduce(0) { $0 + $1.stars })",
                                    total: "150",
                                    icon: "star.fill",
                                    color: .yellow
                                )
                            }
                            
                            HStack(spacing: 12) {
                                DetailedStatCard(
                                    title: "Best Score",
                                    value: "\(gameService.levels.map { $0.bestScore }.max() ?? 0)",
                                    total: "",
                                    icon: "trophy.fill",
                                    color: Color(hex: "FF3C00")
                                )
                                
                                DetailedStatCard(
                                    title: "Levels Unlocked",
                                    value: "\(gameService.levels.filter { $0.isUnlocked }.count)",
                                    total: "50",
                                    icon: "lock.open.fill",
                                    color: .blue
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Tips
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Gameplay Tips")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        TipRow(icon: "lightbulb.fill", text: "Plan your moves ahead for better results")
                        TipRow(icon: "star.fill", text: "Fewer moves = more stars and points")
                        TipRow(icon: "arrow.triangle.2.circlepath", text: "Watch the planet rotation carefully")
                        TipRow(icon: "timer", text: "Hard levels have time limits")
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.orange.opacity(0.1))
                    )
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showInstructions) {
            GameInstructionsView()
        }
    }
}

struct GameModeCard: View {
    let icon: String
    let title: String
    let description: String
    let progress: String
    let color: Color
    let badge: String?
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 60, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.15))
                )
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.black)
                    
                    if let badge = badge {
                        Text(badge)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(color)
                            )
                    }
                }
                
                Text(description)
                    .font(.system(size: 13))
                    .foregroundColor(.black.opacity(0.6))
                    .lineLimit(2)
                
                Text(progress)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(color)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black.opacity(0.3))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 20)
    }
}

struct DetailedStatCard: View {
    let title: String
    let value: String
    let total: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                if total.isEmpty {
                    Text(value)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                } else {
                    HStack(spacing: 2) {
                        Text(value)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                        Text("/\(total)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black.opacity(0.4))
                    }
                }
                
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(.black.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct TipRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.orange)
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.black.opacity(0.8))
                .lineSpacing(4)
            
            Spacer()
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "FF3C00"))
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
            
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(.black.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "FF3C00").opacity(0.1))
        )
    }
}

#Preview {
    ContentView()
}
