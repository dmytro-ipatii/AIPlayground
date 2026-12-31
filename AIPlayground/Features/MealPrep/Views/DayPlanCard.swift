//
//  DayPlanCard.swift
//  AIPlayground
//
//  One page of the weekly plan carousel: the day, its meal with time,
//  servings and price, then Ingredients and Recipe. The Figma file only has
//  placeholder lines ("Empty") for those two sections, so they show skeletons.
//  The card runs to the bottom of the screen and scrolls when its content is
//  taller than the space, unless the page around it scrolls instead.
//

import SwiftUI

struct DayPlanCard: View {
    let day: DayPlan
    /// `false` shows the card at its natural height, for a page that scrolls itself.
    var scrolls = true

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: DSRadius.xl, topTrailingRadius: DSRadius.xl)
    }

    var body: some View {
        Group {
            if scrolls {
                ScrollView { content }
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollIndicators(.hidden)
            } else {
                content
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(DSColor.surface, in: shape)
        .clipShape(shape)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: DSSpacing.cardSectionGap) {
            Text(day.weekday.name())
                .dsTextStyle(.title3)
                .accessibilityAddTraits(.isHeader)

            mealSummary

            PlaceholderSection(title: "Ingredients")
            PlaceholderSection(title: "Recipe")
        }
        .foregroundStyle(DSColor.textPrimary)
        .padding(DSSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var mealSummary: some View {
        VStack(alignment: .leading, spacing: DSSpacing.inline) {
            Text(day.meal.name)
                .dsTextStyle(.bodyEmphasized)

            // Inline when it fits; stacked at large Dynamic Type sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: DSSpacing.inlineGroup) { metaLabels }
                VStack(alignment: .leading, spacing: DSSpacing.inline) { metaLabels }
            }
        }
    }

    @ViewBuilder private var metaLabels: some View {
        DSMetaLabel(
            icon: .clock,
            text: Text(day.meal.prepTime, format: .units(allowed: [.hours, .minutes], width: .abbreviated))
        )
        DSMetaLabel(icon: .user, text: Text("^[\(day.meal.servings) serving](inflect: true)"))
        DSMetaLabel(
            icon: .cash,
            text: Text("\(day.meal.costPerServing, format: .currency(code: Money.currencyCode)) / serving")
        )
    }
}

/// Section heading followed by skeleton lines standing in for its content.
private struct PlaceholderSection: View {
    /// Figma shows four placeholder lines per section.
    private static let lineCount = 4

    let title: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.rowGap) {
            Text(title)
                .dsTextStyle(.labelEmphasized)
                .accessibilityAddTraits(.isHeader)
            ForEach(0..<Self.lineCount, id: \.self) { _ in
                DSSkeletonLine()
            }
        }
    }
}

#Preview {
    DayPlanCard(day: MealPlan.sample.days[0])
        .padding(.horizontal, DSSpacing.carouselInset)
        .padding(.top, DSSpacing.sectionGap)
        .background(DSColor.backgroundBrand)
}
