//
//  GenerateCustomers.swift
//  BurgerBusiness
//
//  Created by Jonas on 30.12.25.
//

func generateCustomers(
    baseCount: Int,
    weatherMultiplier: Double,
    adMultiplier: Double
) -> [Customer] {

    let adjustedCount = Int(
        Double(baseCount) * weatherMultiplier * adMultiplier
    )

    return (0..<adjustedCount).map { _ in
        let roll = Double.random(in: 0...1)
        var cumulative = 0.0

        for type in CustomerType.allCases {
            cumulative += type.probability
            if roll <= cumulative {
                return Customer(type: type)
            }
        }

        return Customer(type: .balanced)
    }
}

func willBuy(
    customer: Customer,
    burger: PreparedBurger,
    qualityMultiplier: Double
) -> Bool {

    let baseCost = burger.burger.cost
    let optimalPrice = baseCost * 2.0 * qualityMultiplier
    let priceScore = optimalPrice / burger.price

    let qualityScore = qualityMultiplier * customer.type.qualityWeight
    let tolerance = customer.type.priceTolerance

    let desire =
        (priceScore * tolerance * 0.6) +
        (qualityScore * 0.4)

    let randomness = Double.random(in: 0.7...1.3)

    return desire * randomness > 1.0
}
