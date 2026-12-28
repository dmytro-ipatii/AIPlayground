//
//  DSDayChip.swift
//  AIPlayground
//
//  Day selector chip from the weekly meal plan. Selected: inverse fill.
//  Unselected: surface fill with a hairline border.
//

import SwiftUI

struct DSDayChip: View {
    let title: Text
    let isSelected: Bool
    let action: () -> Void

    init(title: Text, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    init(title: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) {
        self.init(title: Text(title), isSelected: isSelected, action: action)
    }

    @ScaledMetric(relativeTo: DSTextStyle.label.relativeTo) private var minHeight = DSSize.dayChipHeight

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DSRadius.s)
    }

    var body: some View {
        Button(action: action) {
            title
                .dsTextStyle(.label)
                .lineLimit(1)
                .minimumScaleFactor(DSTypography.minimumScaleFactor)
                .foregroundStyle(isSelected ? DSColor.textOnInverse : DSColor.textPrimary)
                .padding(DSSpacing.compactPadding)
                .frame(maxWidth: .infinity, minHeight: minHeight)
                .background(isSelected ? DSColor.surfaceInverse : DSColor.surface, in: shape)
                .overlay {
                    shape
                        .strokeBorder(DSColor.borderSubtle, lineWidth: DSSize.borderHairline)
                        .opacity(isSelected ? 0 : 1)
                }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(DSEffect.animation, value: isSelected)
    }
}

#Preview {
    @Previewable @State var selected = "Mon"
    HStack(spacing: DSSpacing.inline) {
        ForEach(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], id: \.self) { day in
            DSDayChip(title: LocalizedStringKey(day), isSelected: selected == day) {
                selected = day
            }
        }
    }
    .padding(DSSpacing.screenHorizontal)
    .background(DSColor.backgroundBrand)
}
