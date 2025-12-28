//
//  ResultRow.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

import SwiftUI


struct ResultRow: View {
    let label: String
    let value: String
    var color: Color = .primary
    
    var body: some View {
        HStack {
            Text(label)
                .font(.headline)
            Spacer()
            Text(value)
                .font(.title3)
                .foregroundColor(Color("MinimalGrey"))
                .fontWeight(.semibold)
        }
    }
}
