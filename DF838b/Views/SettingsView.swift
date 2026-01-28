//
//  SettingsView.swift
//  DF838b
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var showResetAlert = false
    @State private var showDifficultyPicker = false
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.spacingXLarge) {
                    Text("Settings")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                        .padding(.top, Theme.spacingXLarge)
                    
                    // Statistics
                    CardView {
                        VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                            Text("Statistics")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Theme.primaryText)
                            
                            Divider()
                                .background(Theme.secondaryText.opacity(0.3))
                            
                            StatRow(label: "Levels Completed", value: "\(progressStore.progress.statistics.totalLevelsCompleted)")
                            StatRow(label: "Total Stars", value: "\(progressStore.progress.statistics.totalStars)")
                            StatRow(label: "Best Endless Score", value: "\(progressStore.progress.statistics.bestEndlessScore)")
                            StatRow(label: "Rewards Collected", value: "\(progressStore.progress.statistics.totalRewardsCollected)")
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    // Difficulty
                    CardView {
                        VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                            Text("Difficulty")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Theme.primaryText)
                            
                            Divider()
                                .background(Theme.secondaryText.opacity(0.3))
                            
                            HStack {
                                Text("Current:")
                                    .font(.system(size: 16))
                                    .foregroundColor(Theme.secondaryText)
                                Spacer()
                                Text(progressStore.progress.selectedDifficulty.displayName)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Theme.primaryText)
                            }
                            
                            SecondaryButton(title: "Change Difficulty") {
                                showDifficultyPicker = true
                            }
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    // Reset
                    CardView {
                        VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                            Text("Reset Progress")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Theme.danger)
                            
                            Text("This will permanently delete all your progress, including levels completed, stars, and collected rewards.")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.secondaryText)
                            
                            Button {
                                showResetAlert = true
                            } label: {
                                Text("Reset Progress")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Theme.primaryText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: Theme.buttonHeight)
                                    .background(Theme.danger)
                                    .cornerRadius(Theme.cornerRadius)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                    
                    Spacer(minLength: Theme.spacingXXLarge)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                progressStore.resetProgress()
            }
        } message: {
            Text("Are you sure you want to reset all progress? This action cannot be undone.")
        }
        .sheet(isPresented: $showDifficultyPicker) {
            DifficultyPickerView(progressStore: progressStore)
        }
    }
}

#Preview {
    NavigationView {
        SettingsView(progressStore: ProgressStore())
    }
}
