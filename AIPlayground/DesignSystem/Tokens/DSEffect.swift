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

    /// Default motion for state changes (selection, progress, press).
    static let animation: Animation = .snappy
}
