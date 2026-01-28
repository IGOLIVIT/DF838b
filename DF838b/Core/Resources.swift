//
//  Resources.swift
//  DF838b
//

import Foundation

struct Resources {
    struct Worlds {
        static let glacier = WorldInfo(
            id: "glacier",
            name: "Glacier Gate",
            description: "The first light beneath the ice"
        )
        
        static let trench = WorldInfo(
            id: "trench",
            name: "Aurora Trench",
            description: "Deep currents flow"
        )
        
        static let rift = WorldInfo(
            id: "rift",
            name: "Silent Rift",
            description: "The abyss calls"
        )
        
        static let all: [WorldInfo] = [glacier, trench, rift]
    }
    
    struct WorldInfo {
        let id: String
        let name: String
        let description: String
    }
    
    static let levelsPerWorld = 15
    static let totalLevels = 45
}
