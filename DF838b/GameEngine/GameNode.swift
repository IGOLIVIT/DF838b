//
//  GameNode.swift
//  DF838b
//

import Foundation

struct GameNode: Identifiable, Hashable {
    let id: UUID
    let x: Int
    let y: Int
    var nodeType: NodeType
    var isInPath: Bool = false
    var isVisited: Bool = false
    
    enum NodeType {
        case normal
        case start
        case exit
        case crackTile
        case freezeSpike
        case voidCurrent
        case reward
    }
    
    init(x: Int, y: Int, nodeType: NodeType = .normal) {
        self.id = UUID()
        self.x = x
        self.y = y
        self.nodeType = nodeType
    }
}
