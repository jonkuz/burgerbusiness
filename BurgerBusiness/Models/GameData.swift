//
//  GameData.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI


struct GameData: Codable, Equatable {
    var money: Double
    var currentDay: Int
    var totalBurgersSold: Int
    var currentWeather: String
    var unlockedBurgers: [String]
    var unlockedAdShields: [String]
    var purchasedUpgrades: [String]
    var dayResults: [DayResultData]
    var lastModified: Date
    
    init() {
        self.money = 1000.0
        self.currentDay = 1
        self.totalBurgersSold = 0
        self.currentWeather = "sunny"
        self.unlockedBurgers = ["Classic Burger"]
        self.unlockedAdShields = ["Basic Flyer"]
        self.purchasedUpgrades = []
        self.dayResults = []
        self.lastModified = Date()
    }
}
