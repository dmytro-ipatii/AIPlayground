//
//  DSSelectionTile.swift
//  AIPlayground
//
//  Choice card from the dietary-needs and nutritional-goals screens: an
//  optional emoji above a label on a subtle rounded tile. Pass `emoji: nil`
//  for the "None" tile.
//
//  The Figma file has no selected state; a brand outline is assumed
//  (`DSColor.brand`, `DSSize.selectionBorder`).
//

import SwiftUI

struct DSSelectionTile: View {
    let emoji: String?
    let title: Text
    let isSelected: Bool
    let action: () -> Void

    @ScaledMetric(relativeTo: DSTextStyle.body.relativeTo) private var minHeight = DSSize.tileHeight

    init(emoji: String? = nil, title: Text, isSelected: Bool, action: @escaping () -> Void) {
        self.emoji = emoji
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    init(emoji: String? = nil, title: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) {
        self.init(emoji: emoji, title: Text(title), isSelected: isSelected, action: action)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DSRadius.l)
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: DSSpacing.inline) {
                if let emoji {
                    Text(emoji)
                        .dsTextStyle(.emojiMedium)
                        .accessibilityHidden(true)
                }
                title
                    .dsTextStyle(.body)
                    .lineLimit(1)
                    .minimumScaleFactor(DSTypography.minimumScaleFactor)
                    .foregroundStyle(DSColor.textPrimary)
            }
            .multilineTextAlignment(.center)
            .padding(DSSpacing.tilePadding)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(DSColor.surfaceSubtle, in: shape)
            .overlay {
                shape
                    .strokeBorder(DSColor.brand, lineWidth: DSSize.selectionBorder)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(DSEffect.animation, value: isSelected)
    }
}

#Preview {
    @Previewable @State var selection = "Veggie"
    let options: [(emoji: String?, title: String)] = [
        (nil, "None"), ("🥕", "Veggie"), ("🌱", "Vegan"),
        ("🐟", "Pescatarian"), ("🌾", "Gluten free"), ("🥛", "Dairy free"),
    ]
    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: DSSpacing.gridGap), count: 2),
              spacing: DSSpacing.gridGap) {
        ForEach(options, id: \.title) { option in
            DSSelectionTile(emoji: option.emoji, title: LocalizedStringKey(option.title),
                            isSelected: selection == option.title) {
                selection = option.title
            }
        }
    }
    .padding(DSSpacing.screenHorizontal)
}
