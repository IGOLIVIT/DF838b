//
//  CollectionView.swift
//  DF838b
//

import SwiftUI

struct CollectionView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Tab selector
                Picker("", selection: $selectedTab) {
                    Text("Skins").tag(0)
                    Text("Aurora Cards").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Theme.spacingXLarge)
                .padding(.top, Theme.spacingLarge)
                
                // Content
                ScrollView {
                    if selectedTab == 0 {
                        SkinsView(progressStore: progressStore)
                    } else {
                        AuroraCardsView(progressStore: progressStore)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SkinsView: View {
    @ObservedObject var progressStore: ProgressStore
    
    var body: some View {
        VStack(spacing: Theme.spacingXLarge) {
            Text("Frostfin Skins")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Theme.primaryText)
                .padding(.top, Theme.spacingXLarge)
            
            ForEach(Skin.allSkins) { skin in
                SkinCard(skin: skin, progressStore: progressStore)
            }
            
            Spacer(minLength: Theme.spacingXXLarge)
        }
        .padding(.horizontal, Theme.spacingXLarge)
    }
}

struct SkinCard: View {
    let skin: Skin
    @ObservedObject var progressStore: ProgressStore
    @State private var showUnlockAlert = false
    
    var isUnlocked: Bool {
        progressStore.progress.unlockedSkins.contains(skin.id)
    }
    
    var body: some View {
        CardView {
            HStack(spacing: Theme.spacingLarge) {
                // Preview
                FrostfinMascot(
                    size: 60,
                    bodyColor: Color(hex: skin.colorScheme.bodyColor) ?? Theme.primaryAccent,
                    finColor: Color(hex: skin.colorScheme.finColor) ?? Theme.accentGlow,
                    tailGlowColor: Color(hex: skin.colorScheme.tailGlowColor) ?? Theme.primaryText
                )
                
                VStack(alignment: .leading, spacing: Theme.spacingMedium) {
                    HStack {
                        Text(skin.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Theme.primaryText)
                        
                        if isUnlocked {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(Theme.success)
                        }
                    }
                    
                    Text(skin.description)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.secondaryText)
                    
                    if !isUnlocked {
                        HStack(spacing: Theme.spacingMedium) {
                            if skin.unlockCost.pearlShards > 0 {
                                CostBadge(icon: "sparkle", amount: skin.unlockCost.pearlShards)
                            }
                            if skin.unlockCost.glowSeeds > 0 {
                                CostBadge(icon: "leaf.fill", amount: skin.unlockCost.glowSeeds)
                            }
                            if skin.unlockCost.ancientRunes > 0 {
                                CostBadge(icon: "seal.fill", amount: skin.unlockCost.ancientRunes)
                            }
                        }
                    }
                }
                
                Spacer()
                
                if !isUnlocked {
                    Button {
                        if progressStore.unlockSkin(skin.id) {
                            showUnlockAlert = true
                        }
                    } label: {
                        Text("Unlock")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.primaryText)
                            .padding(.horizontal, Theme.spacingLarge)
                            .padding(.vertical, Theme.spacingMedium)
                            .background(Theme.primaryAccent)
                            .cornerRadius(8)
                    }
                }
            }
        }
        .alert("Unlocked!", isPresented: $showUnlockAlert) {
            Button("OK") {}
        } message: {
            Text("You've unlocked \(skin.name)!")
        }
    }
}

struct AuroraCardsView: View {
    @ObservedObject var progressStore: ProgressStore
    
    var body: some View {
        VStack(spacing: Theme.spacingXLarge) {
            Text("Aurora Cards")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Theme.primaryText)
                .padding(.top, Theme.spacingXLarge)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.spacingMedium), count: 2), spacing: Theme.spacingMedium) {
                ForEach(AuroraCard.allCards) { card in
                    AuroraCardView(card: card, progressStore: progressStore)
                }
            }
            
            Spacer(minLength: Theme.spacingXXLarge)
        }
        .padding(.horizontal, Theme.spacingXLarge)
    }
}

struct AuroraCardView: View {
    let card: AuroraCard
    @ObservedObject var progressStore: ProgressStore
    @State private var showUnlockAlert = false
    
    var isUnlocked: Bool {
        progressStore.progress.unlockedAuroraCards.contains(card.id)
    }
    
    var body: some View {
        CardView {
            VStack(spacing: Theme.spacingMedium) {
                // Card preview
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: card.gradientColors.compactMap { Color(hex: $0) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 120)
                    .overlay(
                        isUnlocked ?
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Theme.primaryText)
                        : nil
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                    
                    Text(card.description)
                        .font(.system(size: 12))
                        .foregroundColor(Theme.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                if !isUnlocked {
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            if card.unlockCost.pearlShards > 0 {
                                CostBadge(icon: "sparkle", amount: card.unlockCost.pearlShards, size: 12)
                            }
                            if card.unlockCost.glowSeeds > 0 {
                                CostBadge(icon: "leaf.fill", amount: card.unlockCost.glowSeeds, size: 12)
                            }
                            if card.unlockCost.ancientRunes > 0 {
                                CostBadge(icon: "seal.fill", amount: card.unlockCost.ancientRunes, size: 12)
                            }
                        }
                        
                        Button {
                            if progressStore.unlockAuroraCard(card.id) {
                                showUnlockAlert = true
                            }
                        } label: {
                            Text("Unlock")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Theme.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Theme.primaryAccent)
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
        .alert("Unlocked!", isPresented: $showUnlockAlert) {
            Button("OK") {}
        } message: {
            Text("You've unlocked \(card.name)!")
        }
    }
}

struct CostBadge: View {
    let icon: String
    let amount: Int
    var size: CGFloat = 14
    
    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: size))
            Text("\(amount)")
                .font(.system(size: size, weight: .semibold))
        }
        .foregroundColor(Theme.primaryText)
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(Theme.cardBackground)
        .cornerRadius(6)
    }
}

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    NavigationView {
        CollectionView(progressStore: ProgressStore())
    }
}
