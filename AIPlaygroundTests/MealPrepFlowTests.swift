//
//  MealPrepFlowTests.swift
//  AIPlaygroundTests
//
//  Navigation through Lander → Budget → Dietary needs → Nutritional goals →
//  Weekly meal plan.
//

import Testing
@testable import AIPlayground

@MainActor
struct MealPrepFlowTests {

    @Test func opensOnTheLander() {
        let flow = MealPrepFlow()
        #expect(flow.path.isEmpty)
        #expect(flow.mealPlan == nil)
    }

    @Test func startingOpensTheBudgetQuestion() {
        let flow = MealPrepFlow()
        flow.start()
        #expect(flow.path == [.budget])
    }

    @Test(arguments: [
        (OnboardingStep.budget, 0.25),
        (.dietaryNeeds, 0.5),
        (.nutritionalGoals, 0.75),
    ])
    func progressMatchesFigma(step: OnboardingStep, progress: Double) {
        #expect(step.progress == progress)
    }

    @Test func budgetCanAlwaysContinue() {
        #expect(MealPrepFlow().canContinue(from: .budget))
    }

    @Test func dietaryNeedsNeedAnAnswer() {
        let flow = MealPrepFlow()
        #expect(!flow.canContinue(from: .dietaryNeeds))
        flow.preferences.dietaryNeeds.toggleNoPreference()
        #expect(flow.canContinue(from: .dietaryNeeds))
    }

    @Test func nutritionalGoalsNeedAnAnswer() {
        let flow = MealPrepFlow()
        #expect(!flow.canContinue(from: .nutritionalGoals))
        flow.preferences.nutritionalGoals.toggle(.lowSalt)
        #expect(flow.canContinue(from: .nutritionalGoals))
    }

    @Test func continuingWalksTheQuestionsInOrder() {
        let flow = MealPrepFlow()
        flow.start()
        flow.advance(from: .budget)
        #expect(flow.path == [.budget, .dietaryNeeds])

        flow.preferences.dietaryNeeds.toggle(.veggie)
        flow.advance(from: .dietaryNeeds)
        #expect(flow.path == [.budget, .dietaryNeeds, .nutritionalGoals])
    }

    @Test func anUnansweredQuestionCannotBeSkipped() {
        let flow = MealPrepFlow()
        flow.start()
        flow.advance(from: .budget)
        flow.advance(from: .dietaryNeeds)
        #expect(flow.path == [.budget, .dietaryNeeds])
        #expect(flow.mealPlan == nil)
    }

    @Test func finishingBuildsThePlanFromTheAnswers() {
        var received: MealPreferences?
        let plan = MealPlan(days: [])
        let flow = MealPrepFlow { preferences in
            received = preferences
            return plan
        }

        flow.start()
        flow.preferences.weeklyBudget = 120
        flow.advance(from: .budget)
        flow.preferences.dietaryNeeds.toggle(.vegan)
        flow.advance(from: .dietaryNeeds)
        flow.preferences.nutritionalGoals.toggleNoPreference()
        flow.advance(from: .nutritionalGoals)

        #expect(flow.mealPlan == plan)
        #expect(received == flow.preferences)
        #expect(received?.weeklyBudget == 120)
    }

    @Test func backReturnsToThePreviousScreen() {
        let flow = MealPrepFlow()
        flow.start()
        flow.advance(from: .budget)

        flow.goBack()
        #expect(flow.path == [.budget])
        flow.goBack()
        #expect(flow.path.isEmpty)
        flow.goBack()
        #expect(flow.path.isEmpty)
    }
}
