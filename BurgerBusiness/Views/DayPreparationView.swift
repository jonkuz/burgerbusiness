//
//  DayPreparationView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

import SwiftUI

struct DayPreparationView: View {
    @Bindable var gameManager: GameManager
    @State private var burgerAmounts: [UUID: String] = [:]
    @State private var burgerPrices: [UUID: String] = [:]
    @State private var selectedAdShieldIndex: Int?
    @State private var showingResults = false
    @State private var dayResult: DayResult?
    
    var unlockedBurgers: [Burger] {
        gameManager.burgers.filter { $0.isUnlocked }
    }
    
    var unlockedAdShields: [AdShield] {
        gameManager.adShields.filter { $0.isUnlocked }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header with Weather
                VStack(spacing: 8) {
                    Text("Tag \(gameManager.currentDay)")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Konto: \(String(format: "$%.2f", gameManager.money))")
                        .font(.title2)
                        .foregroundColor(Color("Positive"))
                    
                    // Weather Display
                    HStack(spacing: 8) {
                        Image(systemName: gameManager.currentWeather.icon)
                            .font(.title2)
                            .foregroundColor(gameManager.currentWeather.color)
                        Text(gameManager.currentWeather.rawValue)
                            .font(.headline)
                        Text("(\(Int(gameManager.currentWeather.salesMultiplier * 100))% customers)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(gameManager.currentWeather.color.opacity(0.2))
                    .cornerRadius(8)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color("Brown1").opacity(0.1))
                .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Burger Vorbereitung")
                        .font(.headline)

                    ForEach(unlockedBurgers) { burger in
                        BurgerInputCard(
                            burger: burger,
                            amount: Binding(
                                get: { burgerAmounts[burger.id] ?? "" },
                                set: { burgerAmounts[burger.id] = $0 }
                            ),
                            price: Binding(
                                get: { burgerPrices[burger.id] ?? "" },
                                set: { burgerPrices[burger.id] = $0 }
                            )
                        )
                    }
                }

                
                // Ad Shield Selection
                VStack(alignment: .leading, spacing: 10) {
                    Text("Werbung")
                        .font(.headline)
                    
                    Picker("Ad Shield", selection: $selectedAdShieldIndex) {
                        Text("Keine Werbung").tag(nil as Int?)
                        ForEach(Array(unlockedAdShields.enumerated()), id: \.element.id) { index, shield in
                            Text("\(shield.name) (\(String(format: "%.0f €", shield.cost)))")
                                .tag(index as Int?)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Color("Positive"))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color("Brown1").opacity(0.1))
                .cornerRadius(10)
                
                // Start Day Button
                Button(action: startDay) {
                    Text("Tag starten")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canAffordDay ? Color("MinimalGrey") : Color("Disabled"))
                        .cornerRadius(10)
                }
                .disabled(!canAffordDay)
            }
            .padding()
        }
        .sheet(isPresented: $showingResults) {
            if let result = dayResult {
                DayResultView(result: result, onDismiss: {
                    showingResults = false
                })
            }
        }
    }
    
    var totalCost: Double {
        unlockedBurgers.reduce(0) { sum, burger in
            let amount = Int(burgerAmounts[burger.id] ?? "") ?? 0
            return sum + (Double(amount) * burger.cost)
        }
    }

    var canAffordDay: Bool {
        let adCost = selectedAdShieldIndex != nil
            ? unlockedAdShields[selectedAdShieldIndex!].cost
            : 0
        return gameManager.money >= (totalCost + adCost)
    }

    
    func startDay() {
        let preparedBurgers = unlockedBurgers.compactMap { burger -> PreparedBurger? in
            let amount = Int(burgerAmounts[burger.id] ?? "") ?? 0
            let price = Double(burgerPrices[burger.id] ?? "") ?? 0

            guard amount > 0, price > 0 else { return nil }

            return PreparedBurger(
                burger: burger,
                amount: amount,
                price: price
            )
        }

        guard !preparedBurgers.isEmpty else { return }

        let selectedAdShield = selectedAdShieldIndex != nil
            ? unlockedAdShields[selectedAdShieldIndex!]
            : nil

        dayResult = gameManager.calculateDaySales(
            preparedBurgers: preparedBurgers,
            selectedAdShield: selectedAdShield
        )

        showingResults = true
    }

}
