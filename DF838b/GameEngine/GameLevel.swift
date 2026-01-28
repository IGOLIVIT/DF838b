//
//  GameLevel.swift
//  DF838b
//

import Foundation
import Combine

class GameLevel: ObservableObject {
    let definition: LevelDefinition
    @Published var nodes: [GameNode]
    let gridWidth: Int
    let gridHeight: Int
    @Published var startWarmth: Double
    @Published var currentWarmth: Double
    @Published var selectedPath: [GameNode] = []
    @Published var isRunning: Bool = false
    @Published var currentPathIndex: Int = 0
    @Published var shieldPulseActive: Bool = false
    @Published var shieldPulseTimer: TimeInterval = 0
    private var rng: SeededRandomNumberGenerator
    
    init(definition: LevelDefinition, nodes: [GameNode], gridWidth: Int, gridHeight: Int, startWarmth: Double, currentWarmth: Double) {
        self.definition = definition
        self.nodes = nodes
        self.gridWidth = gridWidth
        self.gridHeight = gridHeight
        self.startWarmth = startWarmth
        self.currentWarmth = currentWarmth
        self.rng = SeededRandomNumberGenerator(seed: definition.seed + 1000) // Offset seed for gameplay events
    }
    
    func getNode(at x: Int, y: Int) -> GameNode? {
        guard x >= 0, x < gridWidth, y >= 0, y < gridHeight else { return nil }
        return nodes[y * gridWidth + x]
    }
    
    func getNodeIndex(at x: Int, y: Int) -> Int? {
        guard x >= 0, x < gridWidth, y >= 0, y < gridHeight else { return nil }
        return y * gridWidth + x
    }
    
    func toggleNodeInPath(_ node: GameNode) {
        guard !isRunning else { return }
        
        if let index = nodes.firstIndex(where: { $0.id == node.id }) {
            if nodes[index].isInPath {
                // Remove from path (and everything after)
                if let pathIndex = selectedPath.firstIndex(where: { $0.id == node.id }) {
                    // Clear all nodes after this in the selected path
                    for i in (pathIndex + 1)..<selectedPath.count {
                        if let nodeIndex = nodes.firstIndex(where: { $0.id == selectedPath[i].id }) {
                            nodes[nodeIndex].isInPath = false
                        }
                    }
                    selectedPath = Array(selectedPath.prefix(pathIndex))
                }
                nodes[index].isInPath = false
            } else {
                // Add to path if adjacent to last node or is first node
                if selectedPath.isEmpty {
                    if nodes[index].nodeType == .start {
                        nodes[index].isInPath = true
                        selectedPath = [nodes[index]]
                    }
                } else if let lastNode = selectedPath.last,
                          isAdjacent(lastNode, nodes[index]) {
                    nodes[index].isInPath = true
                    selectedPath.append(nodes[index])
                }
            }
        }
    }
    
    private func isAdjacent(_ node1: GameNode, _ node2: GameNode) -> Bool {
        let dx = abs(node1.x - node2.x)
        let dy = abs(node1.y - node2.y)
        return (dx == 1 && dy == 0) || (dx == 0 && dy == 1)
    }
    
    func startRun() {
        guard !selectedPath.isEmpty, !isRunning else { return }
        guard selectedPath.first?.nodeType == .start else { return }
        
        isRunning = true
        currentPathIndex = 0
        currentWarmth = startWarmth
    }
    
    func processStep() -> GameState {
        guard isRunning, currentPathIndex < selectedPath.count else {
            return .playing
        }
        
        let currentNode = selectedPath[currentPathIndex]
        
        // Check if next node is a freeze spike and activate shield pulse before reaching it
        if currentPathIndex + 1 < selectedPath.count {
            let nextNode = selectedPath[currentPathIndex + 1]
            if nextNode.nodeType == .freezeSpike && !shieldPulseActive {
                // Activate shield pulse before reaching freeze spike
                let pulseChance = rng.nextDouble()
                if pulseChance < 0.7 { // 70% chance to get shield pulse warning
                    shieldPulseActive = true
                    shieldPulseTimer = 2.0
                }
            }
        }
        
        // Process node effects
        switch currentNode.nodeType {
        case .crackTile:
            currentWarmth -= 5
        case .freezeSpike:
            if !shieldPulseActive {
                return .lost
            }
            shieldPulseActive = false // Consume shield pulse
        case .voidCurrent:
            currentWarmth -= 10
            // Teleport to nearest safe node (simplified: just continue)
        case .reward:
            // Rewards handled separately
            break
        case .exit:
            return .won
        default:
            break
        }
        
        // Normal step cost
        currentWarmth -= 1
        
        // Check warmth
        if currentWarmth <= 0 {
            return .lost
        }
        
        currentPathIndex += 1
        
        return .playing
    }
    
    func handleShieldPulse() {
        shieldPulseActive = false
    }
    
    func reset() {
        selectedPath = []
        isRunning = false
        currentPathIndex = 0
        currentWarmth = startWarmth
        shieldPulseActive = false
        shieldPulseTimer = 0
        rng = SeededRandomNumberGenerator(seed: definition.seed + 1000) // Reset RNG
        
        for i in 0..<nodes.count {
            nodes[i].isInPath = false
            nodes[i].isVisited = false
        }
    }
    
    enum GameState {
        case playing
        case won
        case lost
    }
    
    func calculateStars() -> Int {
        let warmthPercentage = currentWarmth / startWarmth
        if warmthPercentage >= 0.8 {
            return 3
        } else if warmthPercentage >= 0.5 {
            return 2
        } else if warmthPercentage > 0 {
            return 1
        }
        return 0
    }
    
    func getRewards() -> (pearlShards: Int, glowSeeds: Int, ancientRunes: Int) {
        let collectedRewards = selectedPath.filter { $0.nodeType == .reward }.count
        let stars = calculateStars()
        
        let pearlShards = collectedRewards * 2 + stars
        let glowSeeds = collectedRewards + (stars >= 2 ? 1 : 0)
        let ancientRunes = stars == 3 ? 1 : 0
        
        return (pearlShards, glowSeeds, ancientRunes)
    }
}
