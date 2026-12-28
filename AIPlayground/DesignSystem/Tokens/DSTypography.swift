//
//  DSTypography.swift
//  AIPlayground
//
//  Type ramp of the MealPrep design system.
//
//  Sizes and weights come from the Figma file, which uses "Promo". The app
//  renders them in SF Pro (`DSTypography.design`). Every style scales with
//  Dynamic Type relative to the closest iOS text style.
//

import SwiftUI

/// A text style token: Figma size and weight, the iOS text style it scales with,
/// and letter spacing as a fraction of the font size.
struct DSTextStyle {
    let size: CGFloat
    let weight: Font.Weight
    let relativeTo: Font.TextStyle
    /// Letter spacing as a fraction of the size (Figma "2%" → 0.02).
    var trackingPercent: CGFloat = 0

    /// Tracking in points at a given (possibly Dynamic-Type-scaled) size.
    func tracking(forSize size: CGFloat) -> CGFloat {
        size * trackingPercent
    }
}

extension DSTextStyle {
    /// 96 semibold: hero amount (budget "€82").
    static let display = DSTextStyle(size: 96, weight: .semibold, relativeTo: .largeTitle)
    /// 48 semibold: app wordmark ("MealPrep").
    static let hero = DSTextStyle(size: 48, weight: .semibold, relativeTo: .largeTitle)
    /// 40 semibold: brand screen title ("Bon appetit!").
    static let title1 = DSTextStyle(size: 40, weight: .semibold, relativeTo: .largeTitle)
    /// 32 semibold: onboarding question headings.
    static let title2 = DSTextStyle(size: 32, weight: .semibold, relativeTo: .title)
    /// 24 semibold: card titles ("Monday").
    static let title3 = DSTextStyle(size: 24, weight: .semibold, relativeTo: .title2)
    /// 24 medium: prices in cards ("€80").
    static let price = DSTextStyle(size: 24, weight: .medium, relativeTo: .title2)
    /// 20 semibold, 2% tracking: button labels.
    static let button = DSTextStyle(size: 20, weight: .semibold, relativeTo: .title3, trackingPercent: 0.02)
    /// 20 medium: supporting line under hero values ("per week").
    static let subtitle = DSTextStyle(size: 20, weight: .medium, relativeTo: .title3)
    /// 16 semibold: list item titles (recipe name).
    static let bodyEmphasized = DSTextStyle(size: 16, weight: .semibold, relativeTo: .callout)
    /// 16 medium: default body and tile labels.
    static let body = DSTextStyle(size: 16, weight: .medium, relativeTo: .callout)
    /// 14 semibold: section labels ("Ingredients").
    static let labelEmphasized = DSTextStyle(size: 14, weight: .semibold, relativeTo: .subheadline)
    /// 14 medium: compact controls (day chips).
    static let label = DSTextStyle(size: 14, weight: .medium, relativeTo: .subheadline)
    /// 12 regular: meta information ("25 min").
    static let caption = DSTextStyle(size: 12, weight: .regular, relativeTo: .caption)
    /// 40: decorative emoji.
    static let emojiLarge = DSTextStyle(size: 40, weight: .regular, relativeTo: .largeTitle)
    /// 32: emoji inside selection tiles.
    static let emojiMedium = DSTextStyle(size: 32, weight: .regular, relativeTo: .title)
}

enum DSTypography {
    /// Font design for the whole app. Switch to `.rounded` (or swap `font(_:size:)`
    /// to a custom family) here and every style follows.
    static let design: Font.Design = .default

    /// Smallest shrink allowed for single-line labels inside fixed-width
    /// controls (tiles, day chips) at large Dynamic Type sizes, so they scale
    /// down instead of truncating or breaking mid-word.
    static let minimumScaleFactor: CGFloat = 0.5

    static func font(_ style: DSTextStyle, size: CGFloat) -> Font {
        .system(size: size, weight: style.weight, design: design)
    }
}

private struct DSTextStyleModifier: ViewModifier {
    let style: DSTextStyle
    @ScaledMetric private var size: CGFloat

    init(style: DSTextStyle) {
        self.style = style
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTo)
    }

    func body(content: Content) -> some View {
        content
            .font(DSTypography.font(style, size: size))
            .tracking(style.tracking(forSize: size))
    }
}

extension View {
    /// Applies a design-system text style, scaled for Dynamic Type.
    func dsTextStyle(_ style: DSTextStyle) -> some View {
        modifier(DSTextStyleModifier(style: style))
    }
}
