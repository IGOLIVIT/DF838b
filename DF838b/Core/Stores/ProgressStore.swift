//
//  ProgressStore.swift
//  DF838b
//

import Foundation
import SwiftUI
import Combine

class ProgressStore: ObservableObject {
    @Published var progress: GameProgress
    
    private let storageKey = "FrostfinOdysseyProgress"
    
    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = GameProgress()
        }
    }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    func resetProgress() {
        progress = GameProgress()
        save()
    }
    
    func completeOnboarding() {
        progress.hasCompletedOnboarding = true
        save()
    }
    
    func setDifficulty(_ difficulty: Difficulty) {
        progress.selectedDifficulty = difficulty
        save()
    }
    
    func updateLevelProgress(worldId: String, levelNumber: Int, stars: Int, isCompleted: Bool) {
        var worldProgress = progress.getWorldProgress(worldId)
        let oldProgress = worldProgress.getLevelProgress(levelNumber)
        let wasAlreadyCompleted = oldProgress.isCompleted
        let oldStars = oldProgress.stars
        
        worldProgress.updateLevelProgress(levelNumber, stars: stars, isCompleted: isCompleted)
        progress.worlds[worldId] = worldProgress
        
        // Only update statistics if this is a new completion
        if isCompleted && !wasAlreadyCompleted {
            progress.statistics.totalLevelsCompleted += 1
            progress.statistics.totalStars += stars
            
            // Unlock next world if needed
            if worldId == "glacier" && levelNumber == 15 {
                progress.unlockWorld("trench")
            } else if worldId == "trench" && levelNumber == 15 {
                progress.unlockWorld("rift")
            }
        } else if isCompleted && wasAlreadyCompleted {
            // Level was already completed, but we might have better stars
            if stars > oldStars {
                progress.statistics.totalStars += (stars - oldStars)
            }
        }
        
        save()
    }
    
    func addRewards(pearlShards: Int = 0, glowSeeds: Int = 0, ancientRunes: Int = 0) {
        progress.rewardInventory.addRewards(
            pearlShards: pearlShards,
            glowSeeds: glowSeeds,
            ancientRunes: ancientRunes
        )
        progress.statistics.totalRewardsCollected += (pearlShards + glowSeeds + ancientRunes)
        save()
    }
    
    func unlockSkin(_ skinId: String) -> Bool {
        guard let skin = Skin.allSkins.first(where: { $0.id == skinId }) else { return false }
        
        let cost = skin.unlockCost
        if progress.rewardInventory.pearlShards >= cost.pearlShards &&
           progress.rewardInventory.glowSeeds >= cost.glowSeeds &&
           progress.rewardInventory.ancientRunes >= cost.ancientRunes {
            progress.rewardInventory.pearlShards -= cost.pearlShards
            progress.rewardInventory.glowSeeds -= cost.glowSeeds
            progress.rewardInventory.ancientRunes -= cost.ancientRunes
            progress.unlockedSkins.insert(skinId)
            save()
            return true
        }
        return false
    }
    
    func unlockAuroraCard(_ cardId: String) -> Bool {
        guard let card = AuroraCard.allCards.first(where: { $0.id == cardId }) else { return false }
        
        let cost = card.unlockCost
        if progress.rewardInventory.pearlShards >= cost.pearlShards &&
           progress.rewardInventory.glowSeeds >= cost.glowSeeds &&
           progress.rewardInventory.ancientRunes >= cost.ancientRunes {
            progress.rewardInventory.pearlShards -= cost.pearlShards
            progress.rewardInventory.glowSeeds -= cost.glowSeeds
            progress.rewardInventory.ancientRunes -= cost.ancientRunes
            progress.unlockedAuroraCards.insert(cardId)
            save()
            return true
        }
        return false
    }
    
    func updateEndlessScore(_ score: Int) {
        if score > progress.statistics.bestEndlessScore {
            progress.statistics.bestEndlessScore = score
            save()
        }
    }
}
