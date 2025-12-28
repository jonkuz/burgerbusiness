//
//  SkillItemView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI


struct SkillItemView: View {
    let name: String
    let cost: Double
    let description: String
    let canAfford: Bool
    let onPurchase: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(name)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onPurchase) {
                Text("$\(cost, specifier: "%.0f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(canAfford ? Color.green : Color.gray)
                    .cornerRadius(8)
            }
            .disabled(!canAfford)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}
