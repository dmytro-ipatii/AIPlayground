//
//  DSSize.swift
//  AIPlayground
//
//  Fixed component dimensions from the MealPrep Figma file. Sizes of elements
//  that contain text are used as Dynamic-Type-scaled minimums by components.
//

import CoreGraphics

enum DSSize {
    // Buttons
    static let buttonHeight: CGFloat = 72
    static let iconButton: CGFloat = 28
    /// Minimum hit area for small controls (Apple HIG).
    static let minTapTarget: CGFloat = 44

    // Icons
    static let iconGlyph: CGFloat = 20
    static let iconSmall: CGFloat = 16

    // Progress bar
    static let progressBarHeight: CGFloat = 20
    static let progressHighlightHeight: CGFloat = 6
    static let progressHighlightInsetX: CGFloat = 12
    static let progressHighlightInsetY: CGFloat = 3

    // Slider
    static let sliderTrackHeight: CGFloat = 16
    static let sliderThumb: CGFloat = 64

    // Chips, tiles, placeholders
    static let dayChipHeight: CGFloat = 40
    static let tileHeight: CGFloat = 104
    static let skeletonLineHeight: CGFloat = 16
    /// Least height of the day card under the plan's fixed header: room for the
    /// day and its meal. With less, the whole plan scrolls. Not in Figma — assumed.
    static let dayCardMinHeight: CGFloat = 100

    // Artwork
    /// Lander illustration (shopping bag).
    static let heroArtwork: CGFloat = 200

    // Strokes
    static let borderHairline: CGFloat = 1
    /// Selected selection-tile outline. Not specified in Figma — assumed.
    static let selectionBorder: CGFloat = 2
}
