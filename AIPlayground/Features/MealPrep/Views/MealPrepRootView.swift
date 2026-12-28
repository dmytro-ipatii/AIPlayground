//
//  MealPrepRootView.swift
//  AIPlayground
//
//  Entry point of the MealPrep flow. Onboarding (Lander + three questions)
//  lives in a NavigationStack; once a plan exists the stack is replaced by
//  the weekly plan, which has no way back into onboarding (as in Figma).
//

import SwiftUI

struct MealPrepRootView: View {
    @State private var flow = MealPrepFlow()

    var body: some View {
        ZStack {
            if let plan = flow.mealPlan {
                WeeklyMealPlanView(plan: plan)
                    .transition(.push(from: .trailing))
            } else {
                NavigationStack(path: $flow.path) {
                    LanderView(onStart: flow.start)
                        .navigationDestination(for: OnboardingStep.self) { step in
                            OnboardingStepView(step: step, flow: flow)
                        }
                }
                .transition(.push(from: .trailing))
            }
        }
        .animation(DSEffect.animation, value: flow.mealPlan)
    }
}

#Preview {
    MealPrepRootView()
}
