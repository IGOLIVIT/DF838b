//
//  AuroraCard.swift
//  DF838b
//

import Foundation

struct AuroraCard: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let unlockCost: UnlockCost
    let gradientColors: [String]
    
    struct UnlockCost: Codable {
        let pearlShards: Int
        let glowSeeds: Int
        let ancientRunes: Int
    }
    
    var isUnlocked: Bool = false
    
    static let allCards: [AuroraCard] = [
        AuroraCard(
            id: "glacier",
            name: "Glacier Gate",
            description: "The first light",
            unlockCost: UnlockCost(pearlShards: 5, glowSeeds: 3, ancientRunes: 0),
            gradientColors: ["#071B2D", "#33D6E8"]
        ),
        AuroraCard(
            id: "trench",
            name: "Aurora Trench",
            description: "Deep currents",
            unlockCost: UnlockCost(pearlShards: 8, glowSeeds: 5, ancientRunes: 0),
            gradientColors: ["#33D6E8", "#7A4DFF"]
        ),
        AuroraCard(
            id: "rift",
            name: "Silent Rift",
            description: "The abyss calls",
            unlockCost: UnlockCost(pearlShards: 12, glowSeeds: 8, ancientRunes: 1),
            gradientColors: ["#7A4DFF", "#071B2D"]
        ),
        AuroraCard(
            id: "cascade",
            name: "Ice Cascade",
            description: "Frozen waterfall",
            unlockCost: UnlockCost(pearlShards: 15, glowSeeds: 10, ancientRunes: 0),
            gradientColors: ["#33D6E8", "#EAF6FF", "#7A4DFF"]
        ),
        AuroraCard(
            id: "void",
            name: "Void Aurora",
            description: "Ancient light",
            unlockCost: UnlockCost(pearlShards: 25, glowSeeds: 15, ancientRunes: 2),
            gradientColors: ["#1A0A2E", "#7A4DFF", "#FF00FF"]
        ),
        AuroraCard(
            id: "crystal",
            name: "Crystal Field",
            description: "Pure radiance",
            unlockCost: UnlockCost(pearlShards: 20, glowSeeds: 12, ancientRunes: 1),
            gradientColors: ["#EAF6FF", "#A9C3D6", "#33D6E8"]
        )
    ]
}
