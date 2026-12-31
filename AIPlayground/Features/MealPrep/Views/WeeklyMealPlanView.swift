//
//  WeeklyMealPlanView.swift
//  AIPlayground
//
//  Figma "05 Weekly meal plan": the week's estimated cost, a chip per day,
//  and a paged carousel of day cards whose neighbours peek in at the sides.
//  The chips and the carousel stay in sync in both directions. The gear that
//  opens Settings is not in Figma — assumed. When the header leaves too little
//  room for the cards (large Dynamic Type in landscape), the whole plan scrolls.
//

import SwiftUI

struct WeeklyMealPlanView: View {
    let plan: MealPlan
    let onOpenSettings: () -> Void
    @State private var selectedDay: Weekday?
    @ScaledMetric(relativeTo: DSTextStyle.title3.relativeTo) private var cardMinHeight = DSSize.dayCardMinHeight

    init(plan: MealPlan, onOpenSettings: @escaping () -> Void) {
        self.plan = plan
        self.onOpenSettings = onOpenSettings
        _selectedDay = State(initialValue: plan.days.first?.weekday)
    }

    var body: some View {
        ViewThatFits(in: .vertical) {
            page {
                // The ideal height is what ViewThatFits measures; the cards still
                // fill whatever space there is.
                dayCards { LazyHStack(spacing: DSSpacing.carouselGap) { cards(scrolls: true) } }
                    .frame(idealHeight: cardMinHeight)
            }
            ScrollView {
                page {
                    // Not lazy, so the row is as tall as the tallest card.
                    dayCards { HStack(spacing: DSSpacing.carouselGap) { cards(scrolls: false) } }
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .background(DSColor.backgroundBrand)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func page(@ViewBuilder cards: () -> some View) -> some View {
        VStack(spacing: DSSpacing.none) {
            summary
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.top, DSSpacing.screenTop)

            cards()
                .padding(.top, DSSpacing.sectionGap)
        }
    }

    private var summary: some View {
        VStack(spacing: DSSpacing.rowGap) {
            DSIconButton(icon: .settings, accessibilityLabel: Text("Settings"), action: onOpenSettings)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Text("Bon appetit!")
                .dsTextStyle(.title1)
                .foregroundStyle(DSColor.textOnBrand)
                .multilineTextAlignment(.center)
                // Wraps at large Dynamic Type instead of truncating.
                .fixedSize(horizontal: false, vertical: true)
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
                    // An optional never matches a chip's id, so unwrap it.
                    guard let day else { return }
                    withAnimation(DSEffect.animation) {
                        proxy.scrollTo(day, anchor: .center)
                    }
                }
                // Rotating can bring in a new row, which would start at Monday.
                .onGeometryChange(for: CGFloat.self, of: \.size.width) { _ in
                    if let selectedDay {
                        proxy.scrollTo(selectedDay, anchor: .center)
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

    private func cards(scrolls: Bool) -> some View {
        ForEach(plan.days) { day in
            DayPlanCard(day: day, scrolls: scrolls)
                .containerRelativeFrame(.horizontal)
        }
    }

    private func dayCards(@ViewBuilder row: () -> some View) -> some View {
        let row = row()
        return ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                row
                    .scrollTargetLayout()
            }
            .contentMargins(.horizontal, DSSpacing.carouselInset, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $selectedDay)
            .scrollIndicators(.hidden)
            // Rotating can swap the fixed page for the scrolling one, whose new
            // carousel would start at Monday whatever day is selected.
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { _ in
                if let selectedDay {
                    proxy.scrollTo(selectedDay, anchor: .center)
                }
            }
        }
    }
}

#Preview {
    WeeklyMealPlanView(plan: .sample) {}
}
