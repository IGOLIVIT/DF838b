//
//  Skin.swift
//  DF838b
//

import Foundation
import SwiftUI

struct Skin: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let unlockCost: UnlockCost
    let colorScheme: SkinColorScheme
    
    struct UnlockCost: Codable {
        let pearlShards: Int
        let glowSeeds: Int
        let ancientRunes: Int
    }
    
    struct SkinColorScheme: Codable {
        let bodyColor: String
        let finColor: String
        let tailGlowColor: String
    }
    
    var isUnlocked: Bool = false
    
    static let defaultSkin = Skin(
        id: "default",
        name: "Frostfin",
        description: "The original glow",
        unlockCost: UnlockCost(pearlShards: 0, glowSeeds: 0, ancientRunes: 0),
        colorScheme: SkinColorScheme(
            bodyColor: "#33D6E8",
            finColor: "#7A4DFF",
            tailGlowColor: "#EAF6FF"
        ),
        isUnlocked: true
    )
    
    static let allSkins: [Skin] = [
        defaultSkin,
        Skin(
            id: "aurora",
            name: "Aurora",
            description: "Shimmering lights",
            unlockCost: UnlockCost(pearlShards: 10, glowSeeds: 5, ancientRunes: 0),
            colorScheme: SkinColorScheme(
                bodyColor: "#7A4DFF",
                finColor: "#33D6E8",
                tailGlowColor: "#FF6B9D"
            )
        ),
        Skin(
            id: "deep",
            name: "Deep Glow",
            description: "Abyssal radiance",
            unlockCost: UnlockCost(pearlShards: 20, glowSeeds: 10, ancientRunes: 1),
            colorScheme: SkinColorScheme(
                bodyColor: "#071B2D",
                finColor: "#33D6E8",
                tailGlowColor: "#7A4DFF"
            )
        ),
        Skin(
            id: "crystal",
            name: "Crystal",
            description: "Pure ice",
            unlockCost: UnlockCost(pearlShards: 15, glowSeeds: 8, ancientRunes: 0),
            colorScheme: SkinColorScheme(
                bodyColor: "#EAF6FF",
                finColor: "#A9C3D6",
                tailGlowColor: "#33D6E8"
            )
        ),
        Skin(
            id: "void",
            name: "Void",
            description: "Ancient power",
            unlockCost: UnlockCost(pearlShards: 30, glowSeeds: 20, ancientRunes: 3),
            colorScheme: SkinColorScheme(
                bodyColor: "#1A0A2E",
                finColor: "#7A4DFF",
                tailGlowColor: "#FF00FF"
            )
        )
    ]
}
