//
//  LevelDefinition.swift
//  DF838b
//

import Foundation

struct LevelDefinition {
    let worldId: String
    let levelNumber: Int
    let gridWidth: Int
    let gridHeight: Int
    let seed: Int
    let baseWarmth: Double
    let hazardDensity: Double
    
    static func getDefinition(worldId: String, levelNumber: Int) -> LevelDefinition {
        let seed = calculateSeed(worldId: worldId, levelNumber: levelNumber)
        var rng = SeededRandomNumberGenerator(seed: seed)
        
        let baseWidth = 6
        let baseHeight = 8
        let widthVariation = rng.nextInt(upperBound: 3)
        let heightVariation = rng.nextInt(upperBound: 3)
        
        let gridWidth = baseWidth + widthVariation
        let gridHeight = baseHeight + heightVariation
        
        let baseWarmth = 100.0 + Double(levelNumber) * 5.0
        let hazardDensity = 0.1 + Double(levelNumber) * 0.02
        
        return LevelDefinition(
            worldId: worldId,
            levelNumber: levelNumber,
            gridWidth: gridWidth,
            gridHeight: gridHeight,
            seed: seed,
            baseWarmth: baseWarmth,
            hazardDensity: hazardDensity
        )
    }
    
    private static func calculateSeed(worldId: String, levelNumber: Int) -> Int {
        var hash = 0
        for char in worldId.utf8 {
            hash = hash &* 31 &+ Int(char)
        }
        return hash &* 1000 &+ levelNumber
    }
}

struct SeededRandomNumberGenerator {
    private var state: UInt64
    
    init(seed: Int) {
        self.state = UInt64(seed)
    }
    
    mutating func nextInt(upperBound: Int) -> Int {
        state = state &* 1103515245 &+ 12345
        return Int(state % UInt64(upperBound))
    }
    
    mutating func nextDouble() -> Double {
        state = state &* 1103515245 &+ 12345
        return Double(state % 10000) / 10000.0
    }
}
