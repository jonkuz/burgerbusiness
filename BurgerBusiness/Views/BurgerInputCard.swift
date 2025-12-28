//
//  BurgerInputCard.swift
//  BurgerBusiness
//
//  Created by Jonas on 30.12.25.
//
import SwiftUI

struct BurgerInputCard: View {
    let burger: Burger
    @Binding var amount: String
    @Binding var price: String

    var body: some View {
        HStack(spacing: 12) {
            // Burger Image
            Image(burger.image)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundColor(Color("LightBrown"))
            
            VStack(alignment: .leading, spacing: 12) {
                Text(burger.name)
                    .font(.headline)

                HStack {
                    VStack(alignment: .leading) {
                        Text("Anzahl")
                            .font(.caption)
                            .foregroundColor(Color("MinimalGrey"))
                        TextField("0", text: $amount)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading) {
                        Text("Verkaufspreis")
                            .font(.caption)
                            .foregroundColor(Color("MinimalGrey"))
                        TextField("0.00 €", text: $price)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                }

                Text("Herstellungskosten: \(String(format: "%.2f €", burger.cost))")
                    .font(.caption)
                    .foregroundColor(Color("Negative"))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("LightBrown").opacity(0.1))
        .cornerRadius(12)
    }
}
