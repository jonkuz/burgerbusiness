//
//  Models.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

import SwiftUI

struct AdShield: Identifiable, Codable {
    let id: UUID
    var name: String
    var cost: Double
    var effectivenessMultiplier: Double
    var isUnlocked: Bool
    
    init(id: UUID = UUID(), name: String, cost: Double, effectivenessMultiplier: Double, isUnlocked: Bool = false) {
        self.id = id
        self.name = name
        self.cost = cost
        self.effectivenessMultiplier = effectivenessMultiplier
        self.isUnlocked = isUnlocked
    }
}

struct BurgerUpgrade: Identifiable, Codable {
    let id: UUID
    var name: String
    var cost: Double
    var qualityBonus: Double
    var isPurchased: Bool
    
    init(id: UUID = UUID(), name: String, cost: Double, qualityBonus: Double, isPurchased: Bool = false) {
        self.id = id
        self.name = name
        self.cost = cost
        self.qualityBonus = qualityBonus
        self.isPurchased = isPurchased
    }
}

enum Weather: String, CaseIterable, Codable {
    case sunny = "Sonning"
    case cloudy = "Bewölkt"
    case rainy = "Regen"
    case stormy = "Sturm"
    
    var icon: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .stormy: return "cloud.bolt.rain.fill"
        }
    }
    
    var salesMultiplier: Double {
        switch self {
        case .sunny: return 1.3      // Great weather, more customers
        case .cloudy: return 1.0     // Normal weather
        case .rainy: return 0.7      // Fewer people go out
        case .stormy: return 0.4     // Very few customers
        }
    }
    
    var color: Color {
        switch self {
        case .sunny: return .yellow
        case .cloudy: return .gray
        case .rainy: return .blue
        case .stormy: return .purple
        }
    }
}

struct DayResult {
    var burgersSold: Int
    var revenue: Double
    var profit: Double
    var weather: Weather
}

struct SkillNode: Identifiable, Hashable {
    let id: UUID
    let name: String
    let cost: Int
    let description: String
    let position: CGPoint          // where it sits in the tree
    let prerequisites: [UUID]
}

struct SkillLink: Identifiable, Hashable {
    let id = UUID()
    let from: UUID
    let to: UUID
}

