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
    /// hero number, blended with `.screen`.
    static let brandShimmer = LinearGradient(
        colors: [DSColor.brand.opacity(0), DSColor.brand, DSColor.brand.opacity(0)],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let brandShimmerBlendMode: BlendMode = .screen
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
