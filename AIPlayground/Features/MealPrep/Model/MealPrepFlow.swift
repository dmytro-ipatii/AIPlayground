//
//  MealPrepFlow.swift
//  AIPlayground
//
//  Drives the MealPrep journey: Lander → three questions → weekly plan.
//  `path` backs the onboarding `NavigationStack`; once the last question is
//  answered, `mealPlan` is set and the root swaps to the plan.
//

import Observation

/// The onboarding questions, in order.
enum OnboardingStep: Hashable, CaseIterable {
    case budget, dietaryNeeds, nutritionalGoals

    /// Progress bar value: the plan itself is the final quarter, so the
    /// questions show 25%, 50% and 75% (as in Figma).
    var progress: Double {
        Double(index + 1) / Double(Self.allCases.count + 1)
    }

    /// The question after this one, or `nil` for the last question.
    var next: OnboardingStep? {
        let all = Self.allCases
        let nextIndex = index + 1
        return nextIndex < all.count ? all[nextIndex] : nil
    }

    private var index: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}

@Observable
final class MealPrepFlow {
    /// Questions currently pushed on top of the Lander.
    var path: [OnboardingStep] = []
    var preferences = MealPreferences()
    private(set) var mealPlan: MealPlan?

    @ObservationIgnored private let makePlan: (MealPreferences) -> MealPlan

    /// - Parameter makePlan: Builds the week from the answers. Defaults to the
    ///   sample plan until real plan generation exists.
    init(makePlan: @escaping (MealPreferences) -> MealPlan = { _ in .sample }) {
        self.makePlan = makePlan
    }

    func start() {
        path = [.budget]
    }

    func canContinue(from step: OnboardingStep) -> Bool {
        switch step {
        case .budget: true
        case .dietaryNeeds: preferences.dietaryNeeds.isAnswered
        case .nutritionalGoals: preferences.nutritionalGoals.isAnswered
        }
    }

    /// Opens the next question, or builds the plan after the last one.
    func advance(from step: OnboardingStep) {
        guard canContinue(from: step) else { return }
        if let next = step.next {
            path.append(next)
        } else {
            mealPlan = makePlan(preferences)
        }
    }

    /// Back from the first question returns to the Lander.
    func goBack() {
        _ = path.popLast()
    }
}
