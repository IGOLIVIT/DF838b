//
//  ChallengesView.swift
//  DF838b
//

import SwiftUI

struct ChallengesView: View {
    @ObservedObject var progressStore: ProgressStore
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.spacingXLarge) {
                    Text("Challenges")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                        .padding(.top, Theme.spacingXLarge)
                    
                    ChallengeCard(
                        title: "Endless Drift",
                        description: "Survive as long as you can in procedurally generated levels",
                        icon: "infinity",
                        progressStore: progressStore
                    ) {
                        AnyView(EndlessDriftView(progressStore: progressStore))
                    }
                    
                    ChallengeCard(
                        title: "Pulse Trial",
                        description: "Test your reaction time with shield pulse challenges",
                        icon: "bolt.fill",
                        progressStore: progressStore
                    ) {
                        AnyView(PulseTrialView(progressStore: progressStore))
                    }
                    
                    Spacer(minLength: Theme.spacingXXLarge)
                }
                .padding(.horizontal, Theme.spacingXLarge)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ChallengeCard: View {
    let title: String
    let description: String
    let icon: String
    @ObservedObject var progressStore: ProgressStore
    let destination: () -> AnyView
    
    var body: some View {
        NavigationLink(destination: destination()) {
            CardView {
                HStack(spacing: Theme.spacingLarge) {
                    Image(systemName: icon)
                        .font(.system(size: 32))
                        .foregroundColor(Theme.primaryAccent)
                        .frame(width: 50)
                    
                    VStack(alignment: .leading, spacing: Theme.spacingMedium) {
                        Text(title)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Theme.primaryText)
                        
                        Text(description)
                            .font(.system(size: 14))
                            .foregroundColor(Theme.secondaryText)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.secondaryText)
                }
            }
        }
    }
}

struct EndlessDriftView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var currentLevel = 1
    @State private var score = 0
    @State private var showGame = false
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            if showGame {
                NavigationView {
                    LevelPlayView(
                        worldId: "glacier",
                        levelNumber: ((currentLevel - 1) % 15) + 1, // Cycle through levels 1-15
                        progressStore: progressStore
                    )
                    .navigationBarHidden(true)
                    .onAppear {
                        // Reset score tracking when starting
                        if currentLevel == 1 {
                            score = 0
                        }
                    }
                }
                .onDisappear {
                    // When level completes, check if we should continue
                    // This is handled by the level result view
                }
            } else {
                VStack(spacing: Theme.spacingXLarge) {
                    Text("Endless Drift")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                    
                    CardView {
                        VStack(spacing: Theme.spacingLarge) {
                            StatRow(label: "Best Score", value: "\(progressStore.progress.statistics.bestEndlessScore)")
                            
                            if score > 0 {
                                StatRow(label: "Last Score", value: "\(score)")
                            }
                            
                            Text("Survive as many levels as possible!")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.secondaryText)
                                .multilineTextAlignment(.center)
                                .padding(.top, Theme.spacingMedium)
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    PrimaryButton(title: score > 0 ? "Play Again" : "Start") {
                        currentLevel = 1
                        score = 0
                        showGame = true
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    Spacer()
                }
                .padding(.top, Theme.spacingXXLarge)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PulseTrialView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var score = 0
    @State private var timeRemaining = 30.0
    @State private var showPulse = false
    @State private var pulseTimer: Timer?
    @State private var gameTimer: Timer?
    @State private var isPlaying = false
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: Theme.spacingXLarge) {
                Text("Pulse Trial")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Theme.primaryText)
                    .padding(.top, Theme.spacingXLarge)
                
                if !isPlaying {
                    CardView {
                        VStack(spacing: Theme.spacingLarge) {
                            Text("Tap the shield pulse button when it appears!")
                                .font(.system(size: 16))
                                .foregroundColor(Theme.primaryText)
                                .multilineTextAlignment(.center)
                            
                            Text("You have 30 seconds")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.secondaryText)
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    PrimaryButton(title: "Start") {
                        startGame()
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                } else {
                    CardView {
                        VStack(spacing: Theme.spacingLarge) {
                            StatRow(label: "Score", value: "\(score)")
                            StatRow(label: "Time", value: String(format: "%.1f", timeRemaining))
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    if showPulse {
                        ShieldPulseButton {
                            score += 10
                            showPulse = false
                        }
                        .padding(.horizontal, Theme.spacingXLarge)
                        .transition(.scale.combined(with: .opacity))
                    } else {
                        Text("Wait for the pulse...")
                            .font(.system(size: 18))
                            .foregroundColor(Theme.secondaryText)
                            .frame(height: 60)
                    }
                    
                    SecondaryButton(title: "End Game") {
                        endGame()
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                }
                
                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            endGame()
        }
    }
    
    private func startGame() {
        isPlaying = true
        score = 0
        timeRemaining = 30.0
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            timeRemaining -= 0.1
            if timeRemaining <= 0 {
                endGame()
            }
        }
        
        scheduleNextPulse()
    }
    
    private func scheduleNextPulse() {
        let delay = Double.random(in: 1.0...3.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            if isPlaying {
                withAnimation {
                    showPulse = true
                }
                
                // Auto-fail after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    if showPulse {
                        showPulse = false
                        scheduleNextPulse()
                    }
                }
            }
        }
    }
    
    private func endGame() {
        isPlaying = false
        showPulse = false
        gameTimer?.invalidate()
        gameTimer = nil
        
        if score > 0 {
            progressStore.addRewards(
                pearlShards: score / 10,
                glowSeeds: score / 20
            )
        }
    }
}

#Preview {
    NavigationView {
        ChallengesView(progressStore: ProgressStore())
    }
}
