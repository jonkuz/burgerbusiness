//
//  CustomersModel.swift
//  BurgerBusiness
//
//  Created by Jonas on 30.12.25.
//

enum CustomerType: CaseIterable {
    case priceSensitive
    case qualityLover
    case balanced
    case whale

    var priceTolerance: Double {
        switch self {
        case .priceSensitive: return 0.7
        case .balanced: return 1.0
        case .qualityLover: return 1.2
        case .whale: return 1.5
        }
    }

    var qualityWeight: Double {
        switch self {
        case .priceSensitive: return 0.3
        case .balanced: return 0.6
        case .qualityLover: return 1.0
        case .whale: return 0.8
        }
    }

    var probability: Double {
        switch self {
        case .priceSensitive: return 0.4
        case .balanced: return 0.35
        case .qualityLover: return 0.2
        case .whale: return 0.05
        }
    }
}

