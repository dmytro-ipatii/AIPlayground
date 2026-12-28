//
//  DSInfoCard.swift
//  AIPlayground
//
//  Summary card from the weekly meal plan ("Est. cost  €80 / week").
//

import SwiftUI

struct DSInfoCard: View {
    let title: LocalizedStringKey
    let value: Text
    let unit: LocalizedStringKey

    var body: some View {
        VStack(spacing: DSSpacing.none) {
            Text(title)
                .dsTextStyle(.body)
                .foregroundStyle(DSColor.textSecondary)

            HStack(alignment: .firstTextBaseline, spacing: DSSpacing.inline) {
                value
                    .dsTextStyle(.price)
                Text(unit)
                    .dsTextStyle(.body)
            }
            .foregroundStyle(DSColor.textPrimary)
        }
        .multilineTextAlignment(.center)
        .padding(DSSpacing.compactPadding)
        .frame(maxWidth: .infinity)
        .background(DSColor.surface, in: RoundedRectangle(cornerRadius: DSRadius.m))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    DSInfoCard(
        title: "Est. cost",
        value: Text(80, format: .currency(code: "EUR").precision(.fractionLength(0))),
        unit: "/ week"
    )
    .padding(DSSpacing.screenHorizontal)
    .background(DSColor.backgroundBrand)
}
