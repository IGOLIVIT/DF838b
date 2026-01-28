//
//  WorldProgress.swift
//  DF838b
//

import Foundation

struct WorldProgress: Codable {
    let worldId: String
    var levels: [Int: LevelProgress] // level number -> progress
    var isUnlocked: Bool
    
    init(worldId: String, isUnlocked: Bool = false) {
        self.worldId = worldId
        self.levels = [:]
        self.isUnlocked = isUnlocked
    }
    
    func getLevelProgress(_ levelNumber: Int) -> LevelProgress {
        return levels[levelNumber] ?? LevelProgress(isUnlocked: levelNumber == 1 && isUnlocked)
    }
    
    mutating func updateLevelProgress(_ levelNumber: Int, stars: Int, isCompleted: Bool) {
        var progress = levels[levelNumber] ?? LevelProgress()
        progress.isUnlocked = true
        progress.stars = max(progress.stars, stars)
        progress.isCompleted = isCompleted || progress.isCompleted
        levels[levelNumber] = progress
        
        // Unlock next level
        if isCompleted {
            let nextLevel = levelNumber + 1
            if nextLevel <= 15 { // Only unlock if within world limits
                var nextProgress = levels[nextLevel] ?? LevelProgress()
                nextProgress.isUnlocked = true
                levels[nextLevel] = nextProgress
            }
        }
    }
}
