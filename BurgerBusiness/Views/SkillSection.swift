//
//  SkillSection.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI

struct SkillSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
            
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
