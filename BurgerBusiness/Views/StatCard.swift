//
//  StatCard.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            Text(value)
                .font(.title)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color("Brown3").opacity(0.1))
        .cornerRadius(10)
    }
}
