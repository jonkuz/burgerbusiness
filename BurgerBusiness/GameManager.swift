//
//  GameManager.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI

struct PreparedBurger {
    let burger: Burger
    let amount: Int
    let price: Double
}

@Observable
class GameManager {
    var money: Double = 1000.0
    var currentDay: Int = 1
    var totalBurgersSold: Int = 0
    var currentWeather: Weather = .sunny
    
    var burgers: [Burger] = {
        let hamburgerID = UUID()
        let cheeseID = UUID()
        let chickenID = UUID()
        let doubleCheeseID = UUID()

        return [
            Burger(
                id: hamburgerID,
                name: "Hamburger",
                image: "Hamburger",
                cost: 2.0,
                unlockCost: 100,
                description: "Ein Klassiker, beliebt bei allen Kunden",
                prerequisites: [],
                isUnlocked: true
            ),
            Burger(
                id: cheeseID,
                name: "Cheese Burger",
                image: "Cheeseburger",
                cost: 2.5,
                unlockCost: 150,
                description: "Mit Käse für mehr Geschmack",
                prerequisites: [hamburgerID],
                isUnlocked: false
            ),
            Burger(
                id: chickenID,
                name: "Chicken Burger",
                image: "Chickenburger",
                cost: 3.5,
                unlockCost: 250,
                description: "Mit Bacon – sehr beliebt",
                prerequisites: [cheeseID],
                isUnlocked: false
            ),
            Burger(
                id: doubleCheeseID,
                name: "Double Cheese Burger",
                image: "DoubleCheeseburger",
                cost: 5.0,
                unlockCost: 500,
                description: "Für wahre Feinschmecker",
                prerequisites: [chickenID],
                isUnlocked: false
            )
        ]
    }()

    var adShields: [AdShield] = [
        AdShield(name: "Basic Flyer", cost: 10.0, effectivenessMultiplier: 1.0, isUnlocked: true),
        AdShield(name: "Social Media Ad", cost: 50.0, effectivenessMultiplier: 1.5, isUnlocked: false),
        AdShield(name: "Billboard", cost: 150.0, effectivenessMultiplier: 2.0, isUnlocked: false),
        AdShield(name: "TV Commercial", cost: 500.0, effectivenessMultiplier: 3.0, isUnlocked: false)
    ]
    
    var burgerUpgrades: [BurgerUpgrade] = [
        BurgerUpgrade(name: "Premium Ingredients", cost: 200.0, qualityBonus: 0.2, isPurchased: false),
        BurgerUpgrade(name: "Fast Grill", cost: 350.0, qualityBonus: 0.15, isPurchased: false),
        BurgerUpgrade(name: "Secret Sauce", cost: 500.0, qualityBonus: 0.3, isPurchased: false),
        BurgerUpgrade(name: "Master Chef Training", cost: 1000.0, qualityBonus: 0.5, isPurchased: false)
    ]
    
    var dayResults: [DayResult] = []
    
    private var dataManager: FirebaseDataManager?
    private var userId: String?
    
    func initialize(dataManager: FirebaseDataManager, userId: String) {
        self.dataManager = dataManager
        self.userId = userId
        loadFromFirebase()
    }
    
    // Load game state from Firebase
    func loadFromFirebase() {
        guard let data = dataManager?.gameData else { return }
        
        money = data.money
        currentDay = data.currentDay
        totalBurgersSold = data.totalBurgersSold
        currentWeather = Weather(rawValue: data.currentWeather) ?? .sunny
        
        // Restore unlocked items
        for i in 0..<burgers.count {
            burgers[i].isUnlocked = data.unlockedBurgers.contains(burgers[i].name)
        }
        
        for i in 0..<adShields.count {
            adShields[i].isUnlocked = data.unlockedAdShields.contains(adShields[i].name)
        }
        
        for i in 0..<burgerUpgrades.count {
            burgerUpgrades[i].isPurchased = data.purchasedUpgrades.contains(burgerUpgrades[i].name)
        }
        
        // Load day results
        dayResults = data.dayResults.map { resultData in
            DayResult(
                burgersSold: resultData.burgersSold,
                revenue: resultData.revenue,
                profit: resultData.profit,
                weather: Weather(rawValue: resultData.weather) ?? .sunny
            )
        }
    }
    
    // Save game state to Firebase
    func saveToFirebase() {
        guard let dataManager = dataManager, let userId = userId else { return }
        
        var gameData = dataManager.gameData
        gameData.money = money
        gameData.currentDay = currentDay
        gameData.totalBurgersSold = totalBurgersSold
        gameData.currentWeather = currentWeather.rawValue
        gameData.unlockedBurgers = burgers.filter { $0.isUnlocked }.map { $0.name }
        gameData.unlockedAdShields = adShields.filter { $0.isUnlocked }.map { $0.name }
        gameData.purchasedUpgrades = burgerUpgrades.filter { $0.isPurchased }.map { $0.name }
        
        gameData.dayResults = dayResults.map { result in
            DayResultData(
                burgersSold: result.burgersSold,
                revenue: result.revenue,
                profit: result.profit,
                weather: result.weather.rawValue
            )
        }
        
        dataManager.gameData = gameData
        
        Task {
            await dataManager.saveGameData(userId: userId)
        }
    }
    
    func generateNewWeather() {
        let random = Double.random(in: 0...1)
        if random < 0.4 {
            currentWeather = .sunny
        } else if random < 0.7 {
            currentWeather = .cloudy
        } else if random < 0.9 {
            currentWeather = .rainy
        } else {
            currentWeather = .stormy
        }
    }

    func calculateDaySales(
        preparedBurgers: [PreparedBurger],
        selectedAdShield: AdShield?
    ) -> DayResult {

        let adMultiplier = selectedAdShield?.effectivenessMultiplier ?? 1.0
        let adCost = selectedAdShield?.cost ?? 0.0
        let weatherMultiplier = currentWeather.salesMultiplier

        let qualityMultiplier = 1.0 +
            burgerUpgrades
                .filter { $0.isPurchased }
                .reduce(0.0) { $0 + $1.qualityBonus }

        let customers = generateCustomers(
            baseCount: 120,
            weatherMultiplier: weatherMultiplier,
            adMultiplier: adMultiplier
        )

        var remainingStock: [UUID: Int] = [:]
        preparedBurgers.forEach {
            remainingStock[$0.burger.id] = $0.amount
        }

        var totalRevenue = 0.0
        let totalCost = preparedBurgers.reduce(0) {
            $0 + Double($1.amount) * $1.burger.cost
        }
        var burgersSold = 0

        for customer in customers {
            guard let choice = preparedBurgers
                .filter({ (remainingStock[$0.burger.id] ?? 0) > 0 })
                .randomElement()
            else { continue }

            if willBuy(
                customer: customer,
                burger: choice,
                qualityMultiplier: qualityMultiplier
            ) {
                remainingStock[choice.burger.id]! -= 1
                burgersSold += 1
                totalRevenue += choice.price
            }
        }

        let profit = totalRevenue - totalCost - adCost
        money += profit
        totalBurgersSold += burgersSold

        let result = DayResult(
            burgersSold: burgersSold,
            revenue: totalRevenue,
            profit: profit,
            weather: currentWeather
        )

        dayResults.append(result)
        currentDay += 1
        generateNewWeather()
        saveToFirebase()

        return result
    }


    func canUnlock(_ burger: Burger) -> Bool {
        // Prüfen, ob alle Voraussetzungen erfüllt sind
        burger.prerequisites.allSatisfy { prereqID in
            burgers.first(where: { $0.id == prereqID })?.isUnlocked ?? false
        }
    }
    
    func purchaseUpgrade(_ upgrade: BurgerUpgrade) -> Bool {
        guard money >= upgrade.cost else { return false }
        if let index = burgerUpgrades.firstIndex(where: { $0.id == upgrade.id }) {
            burgerUpgrades[index].isPurchased = true
            money -= upgrade.cost
            saveToFirebase()
            return true
        }
        return false
    }

}


extension GameManager {

    var skillNodes: [SkillNode] {
        let burgers = self.burgers

        func depth(of burger: Burger, visited: inout Set<UUID>) -> Int {
            if visited.contains(burger.id) { return 0 }
            visited.insert(burger.id)

            if burger.prerequisites.isEmpty { return 0 }

            let prereqDepths: [Int] = burger.prerequisites.compactMap { id in
                guard let prereq = burgers.first(where: { $0.id == id }) else { return 0 }
                return depth(of: prereq, visited: &visited) + 1
            }
            return prereqDepths.max() ?? 0
        }

        // group burgers by depth (column)
        var columns: [Int: [Burger]] = [:]
        for burger in burgers {
            var visited = Set<UUID>()
            let d = depth(of: burger, visited: &visited)
            columns[d, default: []].append(burger)
        }

        let columnWidth: CGFloat = 260
        let rowHeight: CGFloat = 160

        var nodes: [SkillNode] = []

        // sort columns by depth so layout is stable
        for column in columns.keys.sorted() {
            guard let burgersInColumn = columns[column] else { continue }

            for (rowIndex, burger) in burgersInColumn.enumerated() {
                let x = CGFloat(column) * columnWidth
                let y = CGFloat(rowIndex) * rowHeight

                nodes.append(
                    SkillNode(
                        id: burger.id,
                        name: burger.name,
                        cost: burger.unlockCost,
                        description: burger.description,
                        position: CGPoint(x: x, y: y),
                        prerequisites: burger.prerequisites
                    )
                )
            }
        }

        return nodes
    }

    var skillLinks: [SkillLink] {
        skillNodes.flatMap { node in
            node.prerequisites.map { prereqID in
                SkillLink(from: prereqID, to: node.id)
            }
        }
    }

    func burger(for id: UUID) -> Burger? {
        burgers.first(where: { $0.id == id })
    }
}
