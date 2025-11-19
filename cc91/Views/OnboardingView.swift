//
//  OnboardingView.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                TabView(selection: $viewModel.currentPage) {
                    ForEach(0..<viewModel.pages.count, id: \.self) { index in
                        OnboardingPageView(page: viewModel.pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
                
                HStack(spacing: 20) {
                    if viewModel.currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                viewModel.previousPage()
                            }
                        }) {
                            Text("Back")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color(hex: "FF3C00"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "FF3C00").opacity(0.1))
                                )
                        }
                    }
                    
                    Button(action: {
                        withAnimation {
                            viewModel.nextPage()
                        }
                    }) {
                        Text(viewModel.currentPage == viewModel.pages.count - 1 ? "Get Started" : "Next")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: "FF3C00"))
                            )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $viewModel.showNameInput) {
            NameInputView(viewModel: viewModel)
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: page.systemImage)
                .font(.system(size: 80, weight: .thin))
                .foregroundColor(Color(hex: "FF3C00"))
                .padding(.bottom, 20)
            
            Text(page.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Text(page.description)
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(.black.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
            
            Spacer()
        }
    }
}

struct NameInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var isNameFieldFocused: Bool
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(hex: "FF3C00"))
                
                Text("What's your name?")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                
                Text("Your name will appear on the leaderboard")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.black.opacity(0.6))
                    .multilineTextAlignment(.center)
                
                TextField("Enter your name", text: $viewModel.playerName)
                    .font(.system(size: 17))
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.05))
                    )
                    .padding(.horizontal, 40)
                    .focused($isNameFieldFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        viewModel.completeOnboarding()
                    }
                
                Spacer()
                
                Button(action: {
                    viewModel.completeOnboarding()
                }) {
                    Text("Start Playing")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "FF3C00"))
                        )
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            isNameFieldFocused = true
        }
        .interactiveDismissDisabled()
    }
}

