//
//  DayResultView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI

struct DayResultView: View {
    let result: DayResult
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Tag geschafft!")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            // Weather indicator
            HStack(spacing: 8) {
                Image(systemName: result.weather.icon)
                    .font(.title)
                    .foregroundColor(result.weather.color)
                Text(result.weather.rawValue)
                    .font(.title3)
            }
            
            VStack(spacing: 15) {
                ResultRow(label: "Verkaufte Burger", value: "\(result.burgersSold)")
                ResultRow(label: "Umsatz", value: String(format: "%.2f €", result.revenue))
                ResultRow(
                    label: "Gewinn",
                    value: String(format: "%.2f €", result.profit),
                    color: result.profit >= 0 ? .green : .red
                )
            }
            .padding()
            .background(Color("LightBrown").opacity(0.1))
            .cornerRadius(10)
            
            Button(action: onDismiss) {
                Text("Weiter")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("Cheese"))
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}
