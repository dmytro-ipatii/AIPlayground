//
//  BudgetPicker.swift
//  AIPlayground
//
//  Answer controls of "What’s your budget?": the weekly amount with the
//  brand shimmer, "per week", and the slider that changes it.
//

import SwiftUI

struct BudgetPicker: View {
    @Binding var budget: Double

    private var amount: Text {
        Text(budget, format: .currency(code: Money.currencyCode).precision(.fractionLength(0)))
    }

    var body: some View {
        VStack(spacing: DSSpacing.none) {
            VStack(spacing: DSSpacing.none) {
                amount
                    .dsTextStyle(.display)
                    .monospacedDigit()
                    .foregroundStyle(DSColor.textEmphasis)
                    .lineLimit(1)
                    .minimumScaleFactor(DSTypography.minimumScaleFactor)
                    .contentTransition(.numericText(value: budget))
                    .animation(DSEffect.animation, value: budget)
                    .dsShimmer()

                Text("per week")
                    .dsTextStyle(.subtitle)
                    .foregroundStyle(DSColor.textSecondary)
            }
            .accessibilityElement(children: .combine)

            DSSlider(value: $budget, in: MealPreferences.budgetRange, step: MealPreferences.budgetStep)
                .accessibilityLabel(Text("Weekly budget"))
                .accessibilityValue(amount)
                .padding(.horizontal, DSSpacing.inline)
                .padding(.top, DSSpacing.valueToControl)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    @Previewable @State var budget = 82.0
    BudgetPicker(budget: $budget)
        .padding(DSSpacing.screenHorizontal)
        .background(DSColor.backgroundCanvas)
}
