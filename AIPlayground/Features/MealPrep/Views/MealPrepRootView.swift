//
//  MealPrepRootView.swift
//  AIPlayground
//
//  Entry point of the MealPrep flow. Onboarding (Lander + three questions)
//  lives in a DovetailRouterView, and each question pushes the next one with
//  its router; once a plan exists the router is replaced by the weekly plan,
//  which has no way back into onboarding (as in Figma).
//

import DovetailRouter
import SwiftUI

struct MealPrepRootView: View {
    @State private var flow = MealPrepFlow()

    var body: some View {
        ZStack {
            if let plan = flow.mealPlan {
                WeeklyMealPlanView(plan: plan)
                    .transition(.push(from: .trailing))
            } else {
                DovetailRouterView { router in
                    LanderView {
                        router.showScreen(.push) { router in
                            OnboardingStepView(step: .first, flow: flow, router: router)
                        }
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
