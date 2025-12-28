//
//  StatsView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

import SwiftUI

struct StatsView: View {
    @Bindable var gameManager: GameManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 10) {
                    StatCard(title: "Aktueller Tag", value: "\(gameManager.currentDay)")
                    ResultRow(label: "Gesamtumsatz", value: String(format: "%.2f €", gameManager.money))
                    StatCard(title: "Insgesamt verkaufte Burger", value: "\(gameManager.totalBurgersSold)")
                }
                
                if !gameManager.dayResults.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Deine letzten Tage")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        let recentResults = Array(gameManager.dayResults.suffix(10))
                        let startDay = max(1, gameManager.dayResults.count - 9)
                        
                        ForEach(Array(recentResults.enumerated()), id: \.offset) { index, result in
                            HStack {
                                Text("Tag \(startDay + index)")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(result.burgersSold) verkauft")
                                    .font(.caption)
                                Text(String(format: "%.2f €", result.profit))
                                    .font(.caption)
                                    .foregroundColor(result.profit >= 0 ? Color("Positive") : Color("Negative"))
                            }
                            .padding()
                            .background(Color("LightBrown").opacity(0.1))
                            .cornerRadius(8)
                        }
                    }.padding()
                }
            }.padding()
        }
    }
}

