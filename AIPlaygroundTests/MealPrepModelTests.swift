//
//  MealPrepModelTests.swift
//  AIPlaygroundTests
//
//  The onboarding answers, the weekly plan and its cost.
//

import Foundation
import Testing
@testable import AIPlayground

@MainActor
struct PreferenceSelectionTests {
    typealias Selection = PreferenceSelection<DietaryNeed>

    @Test func startsUnanswered() {
        let selection = Selection.unanswered
        #expect(!selection.isAnswered)
        #expect(!selection.isNoPreference)
        #expect(!selection.contains(.veggie))
    }

    @Test func choosingNoneAnswersTheQuestion() {
        var selection = Selection.unanswered
        selection.toggleNoPreference()
        #expect(selection == .noPreference)
        #expect(selection.isNoPreference)
        #expect(selection.isAnswered)
    }

    @Test func choosingNoneAgainClearsTheAnswer() {
        var selection = Selection.noPreference
        selection.toggleNoPreference()
        #expect(selection == .unanswered)
    }

    @Test func optionsCombine() {
        var selection = Selection.unanswered
        selection.toggle(.vegan)
        selection.toggle(.glutenFree)
        #expect(selection == .options([.vegan, .glutenFree]))
        #expect(selection.contains(.vegan))
        #expect(!selection.contains(.veggie))
        #expect(selection.isAnswered)
    }

    @Test func choosingAnOptionAgainRemovesIt() {
        var selection = Selection.options([.vegan, .glutenFree])
        selection.toggle(.vegan)
        #expect(selection == .options([.glutenFree]))
    }

    @Test func removingTheLastOptionClearsTheAnswer() {
        var selection = Selection.options([.vegan])
        selection.toggle(.vegan)
        #expect(selection == .unanswered)
    }

    @Test func noneReplacesChosenOptions() {
        var selection = Selection.options([.vegan, .dairyFree])
        selection.toggleNoPreference()
        #expect(selection == .noPreference)
    }

    @Test func anOptionReplacesNone() {
        var selection = Selection.noPreference
        selection.toggle(.pescatarian)
        #expect(selection == .options([.pescatarian]))
    }
}

@MainActor
struct MealPreferencesTests {
    @Test func dietaryNeedsMatchFigma() {
        #expect(DietaryNeed.allCases.map(\.emoji) == ["🥕", "🌱", "🐟", "🌾", "🥛"])
        #expect(DietaryNeed.allCases.map { String(localized: $0.title) }
                == ["Veggie", "Vegan", "Pescatarian", "Gluten free", "Dairy free"])
    }

    @Test func nutritionalGoalsMatchFigma() {
        #expect(NutritionalGoal.allCases.map(\.emoji) == ["🥩", "🍯", "🫑", "🍝", "🧂"])
        #expect(NutritionalGoal.allCases.map { String(localized: $0.title) }
                == ["High protein", "Low sugar", "Low fat", "Low carbs", "Low salt"])
    }

    @Test func startsWithTheFigmaBudgetAndNoAnswers() {
        let preferences = MealPreferences()
        #expect(preferences.weeklyBudget == 82)
        #expect(MealPreferences.budgetRange.contains(preferences.weeklyBudget))
        #expect(!preferences.dietaryNeeds.isAnswered)
        #expect(!preferences.nutritionalGoals.isAnswered)
    }
}

@MainActor
struct WeekdayTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        return calendar
    }()

    @Test func weekStartsOnMonday() {
        #expect(Weekday.allCases.map { $0.shortName(in: calendar) }
                == ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
    }

    @Test func fullNamesComeFromTheCalendar() {
        #expect(Weekday.monday.name(in: calendar) == "Monday")
        #expect(Weekday.sunday.name(in: calendar) == "Sunday")
    }
}

@MainActor
struct MealPlanTests {
    @Test func samplePlanCoversTheWholeWeekInOrder() {
        #expect(MealPlan.sample.days.map(\.weekday) == Weekday.allCases)
    }

    @Test func sampleMondayMatchesFigma() throws {
        let monday = try #require(MealPlan.sample.days.first).meal
        #expect(monday.name == "BBQ Chicken Loaded Jackets")
        #expect(monday.prepTime == .seconds(25 * 60))
        #expect(monday.servings == 2)
        #expect(monday.costPerServing == Decimal(string: "4.18"))
    }

    @Test func estimatedCostAddsUpEveryServing() throws {
        let plan = MealPlan(days: [
            DayPlan(weekday: .monday, meal: Meal(name: "A", prepTime: .seconds(60), servings: 2,
                                                 costPerServing: try #require(Decimal(string: "4.18")))),
            DayPlan(weekday: .tuesday, meal: Meal(name: "B", prepTime: .seconds(60), servings: 3,
                                                  costPerServing: 1)),
        ])
        #expect(plan.estimatedCost == Decimal(string: "11.36"))
    }

    @Test func sampleCostMatchesFigma() {
        #expect(MealPlan.sample.estimatedCost == 80)
    }
}
