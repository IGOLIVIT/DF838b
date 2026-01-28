//
//  LevelResultView.swift
//  DF838b
//

import SwiftUI

struct LevelResultView: View {
    let worldId: String
    let levelNumber: Int
    let gameState: GameLevel.GameState
    let stars: Int
    let warmthRemaining: Double
    let rewards: (pearlShards: Int, glowSeeds: Int, ancientRunes: Int)
    @ObservedObject var progressStore: ProgressStore
    @Environment(\.dismiss) var dismiss
    @State private var showParticles = false
    var onNextLevel: ((Int) -> Void)? = nil
    
    var isWin: Bool {
        gameState == .won
    }
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            if showParticles && isWin {
                ForEach(0..<20, id: \.self) { _ in
                    ParticleView()
                }
            }
            
            ScrollView {
                VStack(spacing: Theme.spacingXXLarge) {
                    Spacer(minLength: 60)
                    
                    // Result icon
                    Image(systemName: isWin ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(isWin ? Theme.success : Theme.danger)
                        .scaleEffect(showParticles ? 1.2 : 1.0)
                        .animation(.spring(response: 0.5), value: showParticles)
                    
                    Text(isWin ? "Level Complete!" : "Level Failed")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                    
                    // Stars
                    StarRating(stars: stars)
                        .scaleEffect(2.0)
                        .padding(.top, Theme.spacingMedium)
                    
                    // Stats
                    CardView {
                        VStack(spacing: Theme.spacingLarge) {
                            StatRow(label: "Warmth Remaining", value: "\(Int(warmthRemaining))")
                            
                            if isWin {
                                Divider()
                                    .background(Theme.secondaryText.opacity(0.3))
                                
                                Text("Rewards Earned")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Theme.primaryText)
                                
                                if rewards.pearlShards > 0 {
                                    RewardRow(icon: "sparkle", name: "Pearl Shards", amount: rewards.pearlShards)
                                }
                                if rewards.glowSeeds > 0 {
                                    RewardRow(icon: "leaf.fill", name: "Glow Seeds", amount: rewards.glowSeeds)
                                }
                                if rewards.ancientRunes > 0 {
                                    RewardRow(icon: "seal.fill", name: "Ancient Runes", amount: rewards.ancientRunes)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    // Actions
                    VStack(spacing: Theme.spacingLarge) {
                        if isWin {
                            if levelNumber < Resources.levelsPerWorld {
                                PrimaryButton(title: "Next Level") {
                                    // Call callback to open next level before dismissing
                                    onNextLevel?(levelNumber + 1)
                                    dismiss()
                                }
                            } else {
                                PrimaryButton(title: "World Complete!") {
                                    dismiss()
                                }
                            }
                        }
                        
                        SecondaryButton(title: isWin ? "Retry" : "Try Again") {
                            dismiss()
                        }
                        
                        SecondaryButton(title: "Back to Map") {
                            dismiss()
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    Spacer(minLength: 60)
                }
            }
        }
        .onAppear {
            if isWin {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showParticles = true
                }
                
                // Save progress only once
                progressStore.updateLevelProgress(
                    worldId: worldId,
                    levelNumber: levelNumber,
                    stars: stars,
                    isCompleted: true
                )
                progressStore.addRewards(
                    pearlShards: rewards.pearlShards,
                    glowSeeds: rewards.glowSeeds,
                    ancientRunes: rewards.ancientRunes
                )
            }
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16))
                .foregroundColor(Theme.secondaryText)
            Spacer()
            Text(value)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.primaryText)
        }
    }
}

struct RewardRow: View {
    let icon: String
    let name: String
    let amount: Int
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Theme.accentGlow)
            Text(name)
                .font(.system(size: 16))
                .foregroundColor(Theme.primaryText)
            Spacer()
            Text("+\(amount)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.success)
        }
    }
}

struct ParticleView: View {
    @State private var offset = CGSize.zero
    @State private var opacity: Double = 1.0
    
    var body: some View {
        Circle()
            .fill(Theme.accentGlow)
            .frame(width: 8, height: 8)
            .offset(offset)
            .opacity(opacity)
            .onAppear {
                let angle = Double.random(in: 0...(2 * .pi))
                let distance = Double.random(in: 50...150)
                offset = CGSize(
                    width: cos(angle) * distance,
                    height: sin(angle) * distance
                )
                
                withAnimation(.easeOut(duration: 1.0)) {
                    opacity = 0
                }
            }
    }
}

#Preview {
    LevelResultView(
        worldId: "glacier",
        levelNumber: 1,
        gameState: .won,
        stars: 3,
        warmthRemaining: 85,
        rewards: (5, 2, 1),
        progressStore: ProgressStore()
    )
}
