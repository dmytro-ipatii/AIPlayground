//
//  PreferenceTileGrid.swift
//  AIPlayground
//
//  Answer controls of "Any dietary needs?" and "Any nutritional goals?":
//  a "None" tile followed by one tile per option, two per row. Options
//  combine; "None" is exclusive.
//

import SwiftUI

struct PreferenceTileGrid<Option: PreferenceOption>: View {
    @Binding var selection: PreferenceSelection<Option>

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: DSSpacing.gridGap),
        count: DSLayout.tileColumns
    )

    var body: some View {
        LazyVGrid(columns: columns, spacing: DSSpacing.gridGap) {
            DSSelectionTile(title: "None", isSelected: selection.isNoPreference) {
                selection.toggleNoPreference()
            }
            ForEach(Option.allCases) { option in
                DSSelectionTile(
                    emoji: option.emoji,
                    title: Text(option.title),
                    isSelected: selection.contains(option)
                ) {
                    selection.toggle(option)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var selection = PreferenceSelection<DietaryNeed>.options([.veggie])
    PreferenceTileGrid(selection: $selection)
        .padding(DSSpacing.screenHorizontal)
        .background(DSColor.backgroundCanvas)
}
