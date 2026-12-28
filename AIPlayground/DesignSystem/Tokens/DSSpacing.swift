//
//  DSSpacing.swift
//  AIPlayground
//
//  Spacing scale of the MealPrep design system (values from Figma auto-layout
//  gaps and paddings). Prefer the semantic aliases in components.
//

import CoreGraphics

enum DSSpacing {

    // MARK: Scale

    static let none: CGFloat = 0
    static let xxxs: CGFloat = 4
    static let xxs: CGFloat = 8
    static let xs: CGFloat = 10
    static let s: CGFloat = 12
    static let m: CGFloat = 16
    static let l: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 28

    // MARK: Semantic aliases

    /// Screen side margins.
    static let screenHorizontal = l
    /// Gap between a screen header row and its title.
    static let headerToTitle = l
    /// Gap between the back button and the progress bar.
    static let headerItems = xs
    /// Inner padding of large cards (day card).
    static let cardPadding = xl
    /// Gap between sections inside a large card.
    static let cardSectionGap = xxl
    /// Gap between grid items (selection tiles).
    static let gridGap = m
    /// Gap between rows in a section (ingredient lines).
    static let rowGap = s
    /// Gap between icon/emoji and its label, and between day chips.
    static let inline = xxxs
    /// Gap between groups of inline items (meta labels).
    static let inlineGroup = xxs
    /// Padding of compact containers (chips, info card).
    static let compactPadding = xxs
    /// Padding that keeps tile content off the tile edges.
    static let tilePadding = s
}
