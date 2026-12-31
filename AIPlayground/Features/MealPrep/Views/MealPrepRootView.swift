//
//  MealPrepRootView.swift
//  AIPlayground
//
//  Entry point of the MealPrep flow. Onboarding (Lander + three questions)
//  lives in a DovetailRouterView, and each question pushes the next one with
//  its router. Once a plan exists that router is replaced by a second one with
//  the weekly plan, so Back can't reach onboarding. The plan opens Settings as
//  a sheet, and resetting there swaps back to the Lander. Each window has its
//  own flow; the appearance is the app's and shared by all windows.
//

import DovetailRouter
import SwiftUI

struct MealPrepRootView: View {
    let appearance: AppearanceSettings
    @State private var flow = MealPrepFlow()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let plan = flow.mealPlan {
                DovetailRouterView { router in
                    WeeklyMealPlanView(plan: plan) {
                        router.showScreen(.sheet) { router in
                            SettingsView(appearance: appearance, router: router, onReset: flow.reset)
                        }
                    }
                }
                .transition(transition(on: .trailing))
            } else {
                DovetailRouterView { router in
                    LanderView {
                        router.showScreen(.push) { router in
                            OnboardingStepView(step: .first, flow: flow, router: router)
                        }
                    }
                }
                .transition(transition(on: .leading))
            }
        }
        .animation(DSEffect.animation, value: flow.mealPlan)
        .preferredColorScheme(appearance.colorScheme)
    }

    /// Slides a screen in from its side and back out to it: onboarding on the
    /// leading side, the plan on the trailing one. Fades with Reduce Motion on.
    private func transition(on side: Edge) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        // `push(from:)` names the edge a removed view moves away from.
        return .asymmetric(
            insertion: .push(from: side),
            removal: .push(from: side == .leading ? .trailing : .leading)
        )
    }
}

#Preview {
    @Previewable @State var appearance = AppearanceSettings()
    MealPrepRootView(appearance: appearance)
}
