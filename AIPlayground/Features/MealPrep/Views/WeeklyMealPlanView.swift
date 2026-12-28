//
//  WeeklyMealPlanView.swift
//  AIPlayground
//
//  Figma "05 Weekly meal plan": the week's estimated cost, a chip per day,
//  and a paged carousel of day cards whose neighbours peek in at the sides.
//  The chips and the carousel stay in sync in both directions.
//

import SwiftUI

struct WeeklyMealPlanView: View {
    let plan: MealPlan
    @State private var selectedDay: Weekday?

    init(plan: MealPlan) {
        self.plan = plan
        _selectedDay = State(initialValue: plan.days.first?.weekday)
    }

    var body: some View {
        VStack(spacing: DSSpacing.none) {
            summary
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.top, DSSpacing.screenTop)

            dayCards
                .padding(.top, DSSpacing.sectionGap)
        }
        .background(DSColor.backgroundBrand)
    }

    private var summary: some View {
        VStack(spacing: DSSpacing.rowGap) {
            Text("Bon appetit!")
                .dsTextStyle(.title1)
                .foregroundStyle(DSColor.textOnBrand)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            DSInfoCard(
                title: "Est. cost",
                value: Text(plan.estimatedCost, format: .currency(code: Money.currencyCode).precision(.fractionLength(0))),
                unit: "/ week"
            )

            dayChips
        }
    }

    /// Seven equal chips when their labels fit; otherwise (large Dynamic Type)
    /// full-size chips in a row that scrolls to follow the selected day.
    private var dayChips: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: DSSpacing.inline) { chipButtons }

            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    HStack(spacing: DSSpacing.inline) { chipButtons }
                }
                .scrollIndicators(.hidden)
                .onChange(of: selectedDay) { _, day in
                    withAnimation(DSEffect.animation) {
                        proxy.scrollTo(day, anchor: .center)
                    }
                }
            }
        }
    }

    private var chipButtons: some View {
        ForEach(plan.days) { day in
            DSDayChip(title: Text(day.weekday.shortName()), isSelected: selectedDay == day.weekday) {
                withAnimation(DSEffect.animation) {
                    selectedDay = day.weekday
                }
            }
            .accessibilityLabel(Text(day.weekday.name()))
        }
    }

    private var dayCards: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: DSSpacing.carouselGap) {
                ForEach(plan.days) { day in
                    DayPlanCard(day: day)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, DSSpacing.carouselInset, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $selectedDay)
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    WeeklyMealPlanView(plan: .sample)
}
