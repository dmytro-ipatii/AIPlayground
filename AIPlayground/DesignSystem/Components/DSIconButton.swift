//
//  DSIconButton.swift
//  AIPlayground
//
//  Figma component "Icon" (Property 1=Default): a 28pt subtle circle with a
//  20pt glyph. The visual stays 28pt, but the hit area is extended to the
//  44pt HIG minimum without changing layout.
//

import SwiftUI

struct DSIconButton: View {
    let icon: DSIcon
    let accessibilityLabel: Text
    let action: () -> Void

    init(icon: DSIcon, accessibilityLabel: Text, action: @escaping () -> Void) {
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    /// Back button: chevron icon labelled "Back".
    static func back(action: @escaping () -> Void) -> DSIconButton {
        DSIconButton(icon: .chevronBigLeft, accessibilityLabel: Text("Back"), action: action)
    }

    var body: some View {
        Button(action: action) {
            icon.image
                .resizable()
                .scaledToFit()
                .frame(width: DSSize.iconGlyph, height: DSSize.iconGlyph)
                .foregroundStyle(DSColor.textPrimary)
                .frame(width: DSSize.iconButton, height: DSSize.iconButton)
                .background(DSColor.surfaceSubtle, in: Circle())
                .contentShape(
                    Rectangle().inset(by: -(DSSize.minTapTarget - DSSize.iconButton) / 2)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

#Preview {
    HStack(spacing: DSSpacing.headerItems) {
        DSIconButton.back {}
        DSProgressBar(progress: 0.25)
    }
    .padding(DSSpacing.screenHorizontal)
}
