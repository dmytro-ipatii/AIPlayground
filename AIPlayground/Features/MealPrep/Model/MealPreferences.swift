//
//  MealPreferences.swift
//  AIPlayground
//
//  What the onboarding questions collect: a weekly budget, dietary needs and
//  nutritional goals.
//

import Foundation

struct MealPreferences: Hashable {
    /// Slider range of the budget screen, in euros per week. Not in Figma — assumed.
    static let budgetRange: ClosedRange<Double> = 20...200
    static let budgetStep: Double = 1

    /// Euros per week. Figma shows €82.
    var weeklyBudget: Double = 82
    var dietaryNeeds: PreferenceSelection<DietaryNeed> = .unanswered
    var nutritionalGoals: PreferenceSelection<NutritionalGoal> = .unanswered
}

/// Answer to a "pick any" question that also offers an exclusive "None" tile.
enum PreferenceSelection<Option: Hashable>: Hashable {
    case unanswered
    /// The person chose "None".
    case noPreference
    /// One or more options; never empty.
    case options(Set<Option>)

    var isAnswered: Bool {
        switch self {
        case .unanswered: false
        case .noPreference: true
        case .options(let options): !options.isEmpty
        }
    }

    var isNoPreference: Bool {
        self == .noPreference
    }

    func contains(_ option: Option) -> Bool {
        if case .options(let options) = self {
            return options.contains(option)
        }
        return false
    }

    /// Selects "None" (dropping any options), or clears it if already selected.
    mutating func toggleNoPreference() {
        self = isNoPreference ? .unanswered : .noPreference
    }

    /// Adds or removes an option. Picking an option replaces "None"; removing
    /// the last option leaves the question unanswered.
    mutating func toggle(_ option: Option) {
        var options: Set<Option> = []
        if case .options(let current) = self {
            options = current
        }
        if options.remove(option) == nil {
            options.insert(option)
        }
        self = options.isEmpty ? .unanswered : .options(options)
    }
}

/// A choice shown as a selection tile.
protocol PreferenceOption: Hashable, CaseIterable, Identifiable where AllCases: RandomAccessCollection {
    var emoji: String { get }
    var title: LocalizedStringResource { get }
}

extension PreferenceOption {
    var id: Self { self }
}

/// Tiles of "Any dietary needs?", in Figma order.
enum DietaryNeed: PreferenceOption {
    case veggie, vegan, pescatarian, glutenFree, dairyFree

    var emoji: String {
        switch self {
        case .veggie: "🥕"
        case .vegan: "🌱"
        case .pescatarian: "🐟"
        case .glutenFree: "🌾"
        case .dairyFree: "🥛"
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .veggie: "Veggie"
        case .vegan: "Vegan"
        case .pescatarian: "Pescatarian"
        case .glutenFree: "Gluten free"
        case .dairyFree: "Dairy free"
        }
    }
}

/// Tiles of "Any nutritional goals?", in Figma order.
enum NutritionalGoal: PreferenceOption {
    case highProtein, lowSugar, lowFat, lowCarbs, lowSalt

    var emoji: String {
        switch self {
        case .highProtein: "🥩"
        case .lowSugar: "🍯"
        case .lowFat: "🫑"
        case .lowCarbs: "🍝"
        case .lowSalt: "🧂"
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .highProtein: "High protein"
        case .lowSugar: "Low sugar"
        case .lowFat: "Low fat"
        case .lowCarbs: "Low carbs"
        case .lowSalt: "Low salt"
        }
    }
}
