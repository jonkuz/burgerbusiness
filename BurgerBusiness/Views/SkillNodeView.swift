//
//  SkillNodeView.swift
//  BurgerBusiness
//
//  Created by Jonas on 30.12.25.
//
import SwiftUI

struct SkillNodeView: View {
    let node: SkillNode
    let canAfford: Bool
    let isUnlocked: Bool
    let onTap: () -> Void

    // Feste Größe für alle Nodes
    let nodeSize = CGSize(width: 220, height: 160)
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(node.name)
                    .font(.headline)
                Text("\(node.cost) €")
                    .font(.subheadline)
                Text(node.description)
                    .font(.caption)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .frame(width: nodeSize.width, height: nodeSize.height)
            .background(isUnlocked ? Color("Positive").opacity(0.1) : Color("Negative").opacity(0.15))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isUnlocked ? Color("StrongGreen") : Color("LightRed"), lineWidth: 2)
            )
            .cornerRadius(12)
            .opacity(canAfford ? 1.0 : 0.5)
        }
        .buttonStyle(.plain)
    }
}
