//
//  DSMetaLabel.swift
//  AIPlayground
//
//  Small icon + caption pair used for recipe meta ("25 min", "2 servings",
//  "€4.18 / serving").
//

import SwiftUI

struct DSMetaLabel: View {
    let icon: DSIcon
    let text: Text

    @ScaledMetric(relativeTo: DSTextStyle.caption.relativeTo) private var iconSize = DSSize.iconSmall

    var body: some View {
        HStack(spacing: DSSpacing.inline) {
            icon.image
                .resizable()
                .scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .accessibilityHidden(true)
            text
                .dsTextStyle(.caption)
        }
        .foregroundStyle(DSColor.textSecondary)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack(spacing: DSSpacing.inlineGroup) {
        DSMetaLabel(icon: .clock, text: Text("25 min"))
        DSMetaLabel(icon: .user, text: Text("2 servings"))
        DSMetaLabel(icon: .cash, text: Text("€4.18 / serving"))
    }
    .padding(DSSpacing.screenHorizontal)
}
