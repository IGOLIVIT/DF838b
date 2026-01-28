//
//  Difficulty.swift
//  DF838b
//

import Foundation

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case calm
    case deep
    case abyss
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .calm: return "Calm"
        case .deep: return "Deep"
        case .abyss: return "Abyss"
        }
    }
    
    var description: String {
        switch self {
        case .calm: return "More warmth, fewer hazards"
        case .deep: return "Balanced challenge"
        case .abyss: return "Tight warmth, more hazards"
        }
    }
    
    var warmthMultiplier: Double {
        switch self {
        case .calm: return 1.5
        case .deep: return 1.0
        case .abyss: return 0.7
        }
    }
    
    var hazardMultiplier: Double {
        switch self {
        case .calm: return 0.6
        case .deep: return 1.0
        case .abyss: return 1.5
        }
    }
}
