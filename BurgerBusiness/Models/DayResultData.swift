//
//  DayResultData.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

struct DayResultData: Codable, Equatable {
    var burgersSold: Int
    var revenue: Double
    var profit: Double
    var weather: String
}
