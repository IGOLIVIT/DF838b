//
//  LevelProgress.swift
//  DF838b
//

import Foundation

struct LevelProgress: Codable {
    var isUnlocked: Bool
    var stars: Int // 0-3
    var isCompleted: Bool
    
    init(isUnlocked: Bool = false, stars: Int = 0, isCompleted: Bool = false) {
        self.isUnlocked = isUnlocked
        self.stars = stars
        self.isCompleted = isCompleted
    }
}
