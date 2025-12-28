//
//  Burger.swift
//  BurgerBusiness
//
//  Created by Jonas on 30.12.25.
//
import SwiftUI


struct Burger: Identifiable, Codable {
    let id: UUID
    let name: String
    let image: String
    let cost: Double
    let unlockCost: Int
    let description: String
    let prerequisites: [UUID]
    var isUnlocked: Bool
}
