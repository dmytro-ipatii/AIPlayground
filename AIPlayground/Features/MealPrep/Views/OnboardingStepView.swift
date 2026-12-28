//
//  OnboardingStepView.swift
//  AIPlayground
//
//  One onboarding question — Figma "02 Budget Selection", "03 Dietary Needs
//  Selection" or "04 Nutritional Goals Selection" — bound to the flow.
//  Continue pushes the next question with the screen's router; Back pops it.
//

import DovetailRouter
import SwiftUI

struct OnboardingStepView: View {
    let step: OnboardingStep
    @Bindable var flow: MealPrepFlow
    let router: Router

    var body: some View {
        OnboardingQuestionScreen(
            progress: step.progress,
            title: title,
            canContinue: flow.canContinue(from: step),
            onBack: router.dismissScreen,
            onContinue: showNext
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

    /// Pushes the next question. After the last one the flow builds the plan
    /// and the root swaps to it, so nothing is pushed.
    private func showNext() {
        guard let next = flow.advance(from: step) else { return }
        router.showScreen(.push) { router in
            OnboardingStepView(step: next, flow: flow, router: router)
        }
    }
}

#Preview("Budget") {
    @Previewable @State var flow = MealPrepFlow()
    DovetailRouterView { router in
        OnboardingStepView(step: .budget, flow: flow, router: router)
    }
}

#Preview("Dietary needs") {
    @Previewable @State var flow = MealPrepFlow()
    DovetailRouterView { router in
        OnboardingStepView(step: .dietaryNeeds, flow: flow, router: router)
    }
}

#Preview("Nutritional goals") {
    @Previewable @State var flow = MealPrepFlow()
    DovetailRouterView { router in
        OnboardingStepView(step: .nutritionalGoals, flow: flow, router: router)
    }
}
