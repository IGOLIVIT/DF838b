//
//  LevelGenerator.swift
//  DF838b
//

import Foundation

class LevelGenerator {
    static func generateLevel(_ definition: LevelDefinition, difficulty: Difficulty) -> GameLevel {
        var rng = SeededRandomNumberGenerator(seed: definition.seed)
        
        var nodes: [GameNode] = []
        
        // Create grid
        for y in 0..<definition.gridHeight {
            for x in 0..<definition.gridWidth {
                nodes.append(GameNode(x: x, y: y))
            }
        }
        
        // Place start (top-left area)
        let startIndex = rng.nextInt(upperBound: min(3, definition.gridWidth)) +
                        rng.nextInt(upperBound: min(2, definition.gridHeight)) * definition.gridWidth
        nodes[startIndex].nodeType = .start
        
        // Place exit (bottom-right area)
        let exitX = definition.gridWidth - 1 - rng.nextInt(upperBound: min(3, definition.gridWidth))
        let exitY = definition.gridHeight - 1 - rng.nextInt(upperBound: min(2, definition.gridHeight))
        let exitIndex = exitY * definition.gridWidth + exitX
        nodes[exitIndex].nodeType = .exit
        
        // Place hazards
        let totalNodes = definition.gridWidth * definition.gridHeight
        let hazardCount = Int(Double(totalNodes) * definition.hazardDensity * difficulty.hazardMultiplier)
        
        var placedHazards = 0
        while placedHazards < hazardCount {
            let index = rng.nextInt(upperBound: totalNodes)
            if nodes[index].nodeType == .normal {
                let hazardType = rng.nextDouble()
                if hazardType < 0.4 {
                    nodes[index].nodeType = .crackTile
                } else if hazardType < 0.7 {
                    nodes[index].nodeType = .freezeSpike
                } else {
                    nodes[index].nodeType = .voidCurrent
                }
                placedHazards += 1
            }
        }
        
        // Place rewards (2-4 per level)
        let rewardCount = 2 + rng.nextInt(upperBound: 3)
        var placedRewards = 0
        while placedRewards < rewardCount {
            let index = rng.nextInt(upperBound: totalNodes)
            if nodes[index].nodeType == .normal {
                nodes[index].nodeType = .reward
                placedRewards += 1
            }
        }
        
        let warmth = definition.baseWarmth * difficulty.warmthMultiplier
        
        return GameLevel(
            definition: definition,
            nodes: nodes,
            gridWidth: definition.gridWidth,
            gridHeight: definition.gridHeight,
            startWarmth: warmth,
            currentWarmth: warmth
        )
    }
}
