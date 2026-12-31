//
//  DSEffect.swift
//  AIPlayground
//
//  Opacity, blend, gradient and motion tokens of the MealPrep design system.
//

import SwiftUI

enum DSEffect {
    /// Progress bar sheen: `DSColor.highlight` at 50%, soft-light blend (Figma).
    static let highlightOpacity: Double = 0.5
    static let highlightBlendMode: BlendMode = .softLight

    /// Button pressed state. Not specified in Figma — assumed.
    static let pressedOpacity: Double = 0.85

    /// Figma "TextAnimationSliding": brand green fading in and out across the
    /// hero number, blended by `brandShimmerBlendMode(for:)`.
    static let brandShimmer = LinearGradient(
        colors: [DSColor.brand.opacity(0), DSColor.brand, DSColor.brand.opacity(0)],
        startPoint: .leading,
        endPoint: .trailing
    )
    /// Blend of the shimmer over the hero number. Light: `.screen`, as in Figma.
    /// Dark: `.multiply`, assumed. `.screen` would vanish over the white text,
    /// while green × white gives a green band. This relies on `DSColor.textEmphasis`
    /// being white in dark mode.
    static func brandShimmerBlendMode(for scheme: ColorScheme) -> BlendMode {
        scheme == .dark ? .multiply : .screen
    }
    /// Band width relative to the text it sweeps (104pt over the 179pt "€82").
    static let shimmerBandWidthRatio: CGFloat = 104.0 / 179.0
    /// Band position shown when Reduce Motion is on: where Figma draws it.
    static let shimmerRestingPhase: Double = 0.39
    /// Seconds per sweep and pause between sweeps. Figma shows a still frame — assumed.
    static let shimmerSweepDuration: Double = 1.6
    static let shimmerPauseDuration: Double = 1.4

    /// Default motion for state changes (selection, progress, press).
    static let animation: Animation = .snappy
}
