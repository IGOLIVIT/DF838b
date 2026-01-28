//
//  HomeView.swift
//  DF838b
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var selectedDestination: String? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.spacingXLarge) {
                        // Header
                        VStack(spacing: Theme.spacingLarge) {
                            FrostfinMascot(size: 120)
                            
                            Text("Welcome back")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(Theme.primaryText)
                            
                            Text("Continue your journey beneath the ice")
                                .font(.system(size: 16))
                                .foregroundColor(Theme.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, Theme.spacingXLarge)
                        .padding(.horizontal, Theme.spacingXLarge)
                        
                        // Daily hint card
                        CardView {
                            VStack(alignment: .leading, spacing: Theme.spacingMedium) {
                                Text("Daily Hint")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Theme.primaryText)
                                
                                Text(generateDailyHint())
                                    .font(.system(size: 14))
                                    .foregroundColor(Theme.secondaryText)
                            }
                        }
                        .padding(.horizontal, Theme.spacingXLarge)
                        
                        // Navigation buttons
                        VStack(spacing: Theme.spacingLarge) {
                            NavigationLink(destination: WorldMapView(progressStore: progressStore)) {
                                MenuCard(title: "Continue Journey", icon: "play.fill")
                            }
                            
                            NavigationLink(destination: WorldMapView(progressStore: progressStore)) {
                                MenuCard(title: "Choose World", icon: "map.fill")
                            }
                            
                            NavigationLink(destination: ChallengesView(progressStore: progressStore)) {
                                MenuCard(title: "Challenges", icon: "flame.fill")
                            }
                            
                            NavigationLink(destination: CollectionView(progressStore: progressStore)) {
                                MenuCard(title: "Collection", icon: "sparkles")
                            }
                            
                            NavigationLink(destination: SettingsView(progressStore: progressStore)) {
                                MenuCard(title: "Settings", icon: "gearshape.fill")
                            }
                        }
                        .padding(.horizontal, Theme.spacingXLarge)
                        .padding(.bottom, Theme.spacingXXLarge)
                    }
                }
            }
        }
    }
    
    private func generateDailyHint() -> String {
        let hints = [
            "Plan your path before starting the run to conserve warmth.",
            "Watch for shield pulse events during hazards.",
            "Collect rewards along the path for better scores.",
            "Different difficulties change warmth and hazard density.",
            "Complete levels with high warmth for more stars."
        ]
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return hints[dayOfYear % hints.count]
    }
}

struct MenuCard: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: Theme.spacingLarge) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Theme.primaryAccent)
                .frame(width: 40)
            
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.primaryText)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.secondaryText)
        }
        .padding(Theme.spacingLarge)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .stroke(Theme.primaryAccent.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

#Preview {
    HomeView(progressStore: ProgressStore())
}
