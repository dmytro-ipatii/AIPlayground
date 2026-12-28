//
//  OnboardingStepView.swift
//  AIPlayground
//
//  One onboarding question — Figma "02 Budget Selection", "03 Dietary Needs
//  Selection" or "04 Nutritional Goals Selection" — bound to the flow.
//

import SwiftUI

struct OnboardingStepView: View {
    let step: OnboardingStep
    @Bindable var flow: MealPrepFlow

    var body: some View {
        OnboardingQuestionScreen(
            progress: step.progress,
            title: title,
            canContinue: flow.canContinue(from: step),
            onBack: flow.goBack,
            onContinue: { flow.advance(from: step) }
        ) {
            switch step {
            case .budget:
                BudgetPicker(budget: $flow.preferences.weeklyBudget)
            case .dietaryNeeds:
                PreferenceTileGrid(selection: $flow.preferences.dietaryNeeds)
            case .nutritionalGoals:
                PreferenceTileGrid(selection: $flow.preferences.nutritionalGoals)
            }
        }
    }

    private var title: LocalizedStringKey {
        switch step {
        case .budget: "What’s your budget?"
        case .dietaryNeeds: "Any dietary needs?"
        case .nutritionalGoals: "Any nutritional goals?"
        }
    }
}

#Preview("Budget") {
    NavigationStack {
        OnboardingStepView(step: .budget, flow: MealPrepFlow())
    }
}

#Preview("Dietary needs") {
    NavigationStack {
        OnboardingStepView(step: .dietaryNeeds, flow: MealPrepFlow())
    }
}

#Preview("Nutritional goals") {
    NavigationStack {
        OnboardingStepView(step: .nutritionalGoals, flow: MealPrepFlow())
    }
}
