//
//  MealPrepFlowTests.swift
//  AIPlaygroundTests
//
//  The order of Lander → Budget → Dietary needs → Nutritional goals →
//  Weekly meal plan. Pushing and popping the screens is the router's job and
//  is covered by MealPrepFlowUITests.
//

import Testing
@testable import AIPlayground

@MainActor
struct MealPrepFlowTests {

    @Test func startsWithoutAPlan() {
        #expect(MealPrepFlow().mealPlan == nil)
    }

    @Test func theFirstQuestionIsTheBudget() {
        #expect(OnboardingStep.first == .budget)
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
        #expect(flow.advance(from: .budget) == .dietaryNeeds)

        flow.preferences.dietaryNeeds.toggle(.veggie)
        #expect(flow.advance(from: .dietaryNeeds) == .nutritionalGoals)
    }

    @Test func anUnansweredQuestionCannotBeSkipped() {
        let flow = MealPrepFlow()
        #expect(flow.advance(from: .dietaryNeeds) == nil)
        #expect(flow.advance(from: .nutritionalGoals) == nil)
        #expect(flow.mealPlan == nil)
    }

    @Test func finishingBuildsThePlanFromTheAnswers() {
        var received: MealPreferences?
        let plan = MealPlan(days: [])
        let flow = MealPrepFlow { preferences in
            received = preferences
            return plan
        }

        flow.preferences.weeklyBudget = 120
        #expect(flow.advance(from: .budget) == .dietaryNeeds)
        flow.preferences.dietaryNeeds.toggle(.vegan)
        #expect(flow.advance(from: .dietaryNeeds) == .nutritionalGoals)
        flow.preferences.nutritionalGoals.toggleNoPreference()
        #expect(flow.advance(from: .nutritionalGoals) == nil)

        #expect(flow.mealPlan == plan)
        #expect(received == flow.preferences)
        #expect(received?.weeklyBudget == 120)
    }

    @Test func resettingClearsTheAnswersAndThePlan() {
        let flow = MealPrepFlow()
        finishOnboarding(flow)
        #expect(flow.mealPlan != nil)

        flow.reset()
        #expect(flow.mealPlan == nil)
        #expect(flow.preferences == MealPreferences())
    }

    @Test func onboardingWorksAgainAfterAReset() {
        let flow = MealPrepFlow()
        finishOnboarding(flow)
        flow.reset()

        #expect(!flow.canContinue(from: .dietaryNeeds))
        #expect(!flow.canContinue(from: .nutritionalGoals))
        finishOnboarding(flow)
        #expect(flow.mealPlan == .sample)
    }

    private func finishOnboarding(_ flow: MealPrepFlow) {
        flow.preferences.weeklyBudget = 120
        #expect(flow.advance(from: .budget) == .dietaryNeeds)
        flow.preferences.dietaryNeeds.toggle(.vegan)
        #expect(flow.advance(from: .dietaryNeeds) == .nutritionalGoals)
        flow.preferences.nutritionalGoals.toggle(.lowSalt)
        #expect(flow.advance(from: .nutritionalGoals) == nil)
    }
}
