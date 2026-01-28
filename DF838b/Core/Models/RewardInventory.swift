//
//  RewardInventory.swift
//  DF838b
//

import Foundation

struct RewardInventory: Codable {
    var pearlShards: Int = 0
    var glowSeeds: Int = 0
    var ancientRunes: Int = 0
    
    mutating func addRewards(pearlShards: Int = 0, glowSeeds: Int = 0, ancientRunes: Int = 0) {
        self.pearlShards += pearlShards
        self.glowSeeds += glowSeeds
        self.ancientRunes += ancientRunes
    }
}
