//
//  MealPlan.swift
//  AIPlayground
//
//  A week of dinners: one meal per day, Monday first.
//

import Foundation

enum Money {
    /// Every price in the design is in euros.
    static let currencyCode = "EUR"
}

struct MealPlan: Hashable {
    let days: [DayPlan]

    /// Cost of every serving in the plan.
    var estimatedCost: Decimal {
        days.reduce(Decimal.zero) { $0 + $1.meal.totalCost }
    }
}

struct DayPlan: Hashable, Identifiable {
    let weekday: Weekday
    let meal: Meal

    var id: Weekday { weekday }
}

struct Meal: Hashable {
    let name: String
    let prepTime: Duration
    let servings: Int
    let costPerServing: Decimal

    var totalCost: Decimal {
        costPerServing * Decimal(servings)
    }
}

/// Days of the week in the order the plan shows them (Monday first).
/// Raw values match `Calendar` weekday numbers (Sunday = 1).
enum Weekday: Int, CaseIterable, Hashable, Identifiable {
    case monday = 2, tuesday = 3, wednesday = 4, thursday = 5, friday = 6, saturday = 7, sunday = 1

    var id: Self { self }

    /// Localized short name ("Mon").
    func shortName(in calendar: Calendar = .autoupdatingCurrent) -> String {
        calendar.shortStandaloneWeekdaySymbols[rawValue - 1]
    }

    /// Localized full name ("Monday").
    func name(in calendar: Calendar = .autoupdatingCurrent) -> String {
        calendar.standaloneWeekdaySymbols[rawValue - 1]
    }
}

// MARK: - Sample data

extension MealPlan {
    /// Placeholder week shown after onboarding until real plan generation exists.
    /// Monday is the meal from the Figma file; the other days are made up so that
    /// the week costs the Figma "Est. cost" of €80.
    static let sample = MealPlan(days: [
        DayPlan(weekday: .monday, meal: Meal(name: "BBQ Chicken Loaded Jackets", prepTime: .minutes(25), servings: 2, costPerServing: .cents(418))),
        DayPlan(weekday: .tuesday, meal: Meal(name: "Lemon Herb Salmon Traybake", prepTime: .minutes(30), servings: 2, costPerServing: .cents(680))),
        DayPlan(weekday: .wednesday, meal: Meal(name: "Chickpea & Spinach Curry", prepTime: .minutes(35), servings: 2, costPerServing: .cents(395))),
        DayPlan(weekday: .thursday, meal: Meal(name: "Ginger Beef Stir-Fry", prepTime: .minutes(20), servings: 2, costPerServing: .cents(560))),
        DayPlan(weekday: .friday, meal: Meal(name: "Garlic Prawn Linguine", prepTime: .minutes(25), servings: 2, costPerServing: .cents(645))),
        DayPlan(weekday: .saturday, meal: Meal(name: "Steak Fajita Bowls", prepTime: .minutes(30), servings: 2, costPerServing: .cents(720))),
        DayPlan(weekday: .sunday, meal: Meal(name: "Sunday Roast Chicken", prepTime: .minutes(75), servings: 2, costPerServing: .cents(582))),
    ])
}

private extension Duration {
    static func minutes(_ minutes: Int64) -> Duration {
        .seconds(minutes * 60)
    }
}

private extension Decimal {
    /// Exact money from whole cents (a float literal would round through `Double`).
    static func cents(_ cents: Int) -> Decimal {
        Decimal(cents) / 100
    }
}
