//
//  OnboardingQuestionScreen.swift
//  AIPlayground
//
//  Shared layout of Figma "02"–"04": back button and progress bar at the top,
//  the question, its answer controls two fifths down the free space, and a
//  Continue button pinned to the bottom. When the content doesn't fit (large
//  Dynamic Type), the question and answers scroll between the fixed bars.
//

import SwiftUI

struct OnboardingQuestionScreen<Content: View>: View {
    let progress: Double
    let title: LocalizedStringKey
    let canContinue: Bool
    let onBack: () -> Void
    let onContinue: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ViewThatFits(in: .vertical) {
            column
            ScrollView {
                column
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaBar(edge: .top) { header }
        .safeAreaBar(edge: .bottom) { continueButton }
        .background(DSColor.backgroundCanvas)
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityAction(.escape, onBack)
    }

    private var header: some View {
        HStack(spacing: DSSpacing.headerItems) {
            DSIconButton.back(action: onBack)
            DSProgressBar(progress: progress)
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.screenTop)
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: DSSpacing.none) {
            Text(title)
                .dsTextStyle(.title2)
                .foregroundStyle(DSColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            DSVerticalBiasLayout(margin: DSLayout.contentMinimumMargin) {
                content
            }
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.headerToTitle)
    }

    private var continueButton: some View {
        Button("Continue", action: onContinue)
            .buttonStyle(.dsPrimary)
            .disabled(!canContinue)
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.bottom, DSSpacing.screenBottom)
    }
}

#Preview {
    OnboardingQuestionScreen(
        progress: 0.5,
        title: "Any dietary needs?",
        canContinue: false,
        onBack: {},
        onContinue: {}
    ) {
        RoundedRectangle(cornerRadius: DSRadius.l)
            .fill(DSColor.surfaceSubtle)
            .frame(height: DSSize.tileHeight)
    }
}
