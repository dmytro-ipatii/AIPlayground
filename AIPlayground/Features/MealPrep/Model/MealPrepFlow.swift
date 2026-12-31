//
//  MealPrepFlow.swift
//  AIPlayground
//
//  Drives the MealPrep journey: Lander → three questions → weekly plan.
//  The flow decides which question comes next; the screens push it with
//  their DovetailRouter. Once the last question is answered, `mealPlan` is
//  set and the root swaps to the plan, until `reset()` starts over.
//

import Observation

/// The onboarding questions, in order.
enum OnboardingStep: Hashable, CaseIterable {
    case budget, dietaryNeeds, nutritionalGoals

    /// The question the Lander opens.
    static var first: OnboardingStep { allCases[0] }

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
    var preferences = MealPreferences()
    private(set) var mealPlan: MealPlan?

    @ObservationIgnored private let makePlan: (MealPreferences) -> MealPlan

    /// - Parameter makePlan: Builds the week from the answers. Defaults to the
    ///   sample plan until real plan generation exists.
    init(makePlan: @escaping (MealPreferences) -> MealPlan = { _ in .sample }) {
        self.makePlan = makePlan
    }

    func canContinue(from step: OnboardingStep) -> Bool {
        switch step {
        case .budget: true
        case .dietaryNeeds: preferences.dietaryNeeds.isAnswered
        case .nutritionalGoals: preferences.nutritionalGoals.isAnswered
        }
    }

    /// Continue on `step`.
    ///
    /// - Returns: The question to show next. `nil` after the last question,
    ///   which builds `mealPlan` instead, and `nil` without doing anything
    ///   while `step` is unanswered.
    func advance(from step: OnboardingStep) -> OnboardingStep? {
        guard canContinue(from: step) else { return nil }
        guard let next = step.next else {
            mealPlan = makePlan(preferences)
            return nil
        }
        return next
    }

    /// Starts over: clears the answers and the plan.
    func reset() {
        preferences = MealPreferences()
        mealPlan = nil
    }
}
