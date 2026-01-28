//
//  WorldMapView.swift
//  DF838b
//

import SwiftUI

struct WorldMapView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var selectedWorld: String? = nil
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.spacingXLarge) {
                    Text("Worlds")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                        .padding(.top, Theme.spacingXLarge)
                    
                    ForEach(Resources.Worlds.all, id: \.id) { world in
                        WorldCard(
                            world: world,
                            progress: progressStore.progress.getWorldProgress(world.id),
                            progressStore: progressStore
                        )
                    }
                    
                    Spacer(minLength: Theme.spacingXXLarge)
                }
                .padding(.horizontal, Theme.spacingXLarge)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WorldCard: View {
    let world: Resources.WorldInfo
    let progress: WorldProgress
    @ObservedObject var progressStore: ProgressStore
    @State private var showLevelGrid = false
    
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.spacingLarge) {
                HStack {
                    VStack(alignment: .leading, spacing: Theme.spacingMedium) {
                        Text(world.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Theme.primaryText)
                        
                        Text(world.description)
                            .font(.system(size: 14))
                            .foregroundColor(Theme.secondaryText)
                    }
                    
                    Spacer()
                    
                    if progress.isUnlocked {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Theme.success)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Theme.secondaryText)
                    }
                }
                
                // Progress summary
                let completedCount = (1...Resources.levelsPerWorld).filter { levelNum in
                    progress.getLevelProgress(levelNum).isCompleted
                }.count
                
                HStack {
                    Text("\(completedCount) / \(Resources.levelsPerWorld) completed")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.secondaryText)
                    
                    Spacer()
                    
                    let totalStars = (1...Resources.levelsPerWorld).reduce(0) { sum, levelNum in
                        sum + progress.getLevelProgress(levelNum).stars
                    }
                    StarRating(stars: min(3, totalStars / 5))
                }
                
                if progress.isUnlocked {
                    PrimaryButton(title: "Enter World") {
                        showLevelGrid = true
                    }
                } else {
                    Text("Complete previous world to unlock")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.spacingMedium)
                }
            }
        }
        .sheet(isPresented: $showLevelGrid) {
            LevelGridView(worldId: world.id, progressStore: progressStore)
        }
    }
}

struct LevelGridView: View {
    let worldId: String
    @ObservedObject var progressStore: ProgressStore
    @Environment(\.dismiss) var dismiss
    @State private var selectedLevel: Int? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.spacingMedium), count: 5), spacing: Theme.spacingMedium) {
                        ForEach(1...Resources.levelsPerWorld, id: \.self) { levelNum in
                            let levelProgress = progressStore.progress.getWorldProgress(worldId).getLevelProgress(levelNum)
                            
                            LevelButton(
                                levelNumber: levelNum,
                                progress: levelProgress,
                                isUnlocked: levelProgress.isUnlocked
                            ) {
                                selectedLevel = levelNum
                            }
                        }
                    }
                    .padding(Theme.spacingXLarge)
                }
            }
            .navigationTitle(Resources.Worlds.all.first(where: { $0.id == worldId })?.name ?? "Levels")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primaryAccent)
                }
            }
            .fullScreenCover(item: $selectedLevel) { levelNum in
                NavigationView {
                    LevelPlayView(
                        worldId: worldId,
                        levelNumber: levelNum,
                        progressStore: progressStore
                    )
                    .navigationBarHidden(true)
                }
            }
        }
    }
}

struct LevelButton: View {
    let levelNumber: Int
    let progress: LevelProgress
    let isUnlocked: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(levelNumber)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isUnlocked ? Theme.primaryText : Theme.secondaryText)
                
                StarRating(stars: progress.stars)
                    .scaleEffect(0.6)
            }
            .frame(width: 60, height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isUnlocked ? Theme.cardBackground : Theme.cardBackground.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isUnlocked ? Theme.primaryAccent : Theme.secondaryText.opacity(0.3),
                                lineWidth: isUnlocked ? 2 : 1
                            )
                    )
            )
        }
        .disabled(!isUnlocked)
    }
}

extension Int: Identifiable {
    public var id: Int { self }
}

#Preview {
    WorldMapView(progressStore: ProgressStore())
}
