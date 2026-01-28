//
//  GameProgress.swift
//  DF838b
//

import Foundation

struct GameProgress: Codable {
    var hasCompletedOnboarding: Bool = false
    var selectedDifficulty: Difficulty = .deep
    var worlds: [String: WorldProgress] = [:]
    var rewardInventory: RewardInventory = RewardInventory()
    var unlockedSkins: Set<String> = ["default"]
    var unlockedAuroraCards: Set<String> = []
    var statistics: Statistics = Statistics()
    
    struct Statistics: Codable {
        var totalLevelsCompleted: Int = 0
        var totalStars: Int = 0
        var bestEndlessScore: Int = 0
        var totalRewardsCollected: Int = 0
    }
    
    init() {
        // Initialize first world as unlocked
        worlds["glacier"] = WorldProgress(worldId: "glacier", isUnlocked: true)
    }
    
    mutating func unlockWorld(_ worldId: String) {
        if worlds[worldId] == nil {
            worlds[worldId] = WorldProgress(worldId: worldId, isUnlocked: true)
        } else {
            worlds[worldId]?.isUnlocked = true
        }
    }
    
    func getWorldProgress(_ worldId: String) -> WorldProgress {
        return worlds[worldId] ?? WorldProgress(worldId: worldId)
    }
}
