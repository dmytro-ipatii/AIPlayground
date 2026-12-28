//
//  DSLayout.swift
//  AIPlayground
//
//  Screen composition tokens of the MealPrep design system.
//

import CoreGraphics

enum DSLayout {
    /// Where main content sits in the free space between a screen's header and
    /// its bottom button: 0 = top, 0.5 = centred, 1 = bottom. The Figma screens
    /// place it two fifths down (free space above : below = 2 : 3).
    static let contentVerticalBias: CGFloat = 0.4
    /// Space kept above and below that content when it barely fits (large
    /// Dynamic Type), so it never touches the title or the button.
    static let contentMinimumMargin: CGFloat = DSSpacing.xl
    /// Columns of the selection-tile grid.
    static let tileColumns = 2
}
