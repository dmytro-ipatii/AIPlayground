//
//  DSColor.swift
//  AIPlayground
//
//  Semantic color roles of the MealPrep design system.
//
//  Two tiers:
//  1. Primitives live in `DesignSystem/Resources/DSColors.xcassets`, one color
//     set per Figma variable (e.g. `Accents/Green` → `AccentsGreen`).
//     Change a value there. Each set has an Any (light) appearance with the
//     Figma value and a Dark appearance, so `Color(.x)` follows the device.
//     Figma only gives light values: each dark value is the dark variant of the
//     Apple system color the Figma variable is named after (`Labels/Primary` →
//     `label`, `Accents/Green` → `systemGreen`…), and is assumed.
//     `VibrantLabelsDarkPrimary` and `GraysBlack` are fixed: they have no Dark
//     appearance and keep their light value.
//  2. Roles (below) say what a color is *for*. Components only use roles.
//     To re-theme, point a role at a different primitive.
//

import SwiftUI

enum DSColor {

    // MARK: Brand

    /// Primary brand color: buttons, progress, highlights. Figma `Accents/Green`.
    static let brand = Color(.accentsGreen)

    // MARK: Backgrounds

    /// Default screen background (onboarding screens). Raw `#FDFFFB` in Figma.
    static let backgroundCanvas = Color(.backgroundsCanvas)
    /// Brand-filled screen background (weekly meal plan). Not a Figma variable:
    /// Figma fills the frame with `Accents/Green`, which `BackgroundsBrand` matches
    /// in light. Its dark deep green (`#155228`) is assumed, so a full screen of
    /// saturated green doesn't glare in dark mode.
    static let backgroundBrand = Color(.backgroundsBrand)

    // MARK: Surfaces

    /// Cards and chips sitting on a background. Figma `Backgrounds/Primary`.
    static let surface = Color(.backgroundsPrimary)
    /// Low-emphasis fills: tiles, tracks, disabled button, skeletons. Figma `Backgrounds/Secondary`.
    static let surfaceSubtle = Color(.backgroundsSecondary)
    /// Raised element on a subtle surface (slider thumb). Figma `Backgrounds/Secondary - Elevated`.
    static let surfaceElevated = Color(.backgroundsSecondaryElevated)
    /// High-contrast selected fill (selected day chip). Figma uses `Grays/Black`,
    /// which has the same light value. `Labels/Primary` is used so it inverts to
    /// white in dark mode (assumed) and still stands out against the black
    /// unselected chips.
    static let surfaceInverse = Color(.labelsPrimary)

    // MARK: Text & icons

    /// Primary text and icons. Figma `Labels/Primary`.
    static let textPrimary = Color(.labelsPrimary)
    /// Supporting text and meta icons. Figma `Labels/Secondary`.
    static let textSecondary = Color(.labelsSecondary)
    /// Disabled text. Figma `Labels/Quaternary`.
    static let textDisabled = Color(.labelsQuaternary)
    /// Hero numbers (budget amount). Figma `Labels - Vibrant/Primary`.
    static let textEmphasis = Color(.labelsVibrantPrimary)
    /// Text on `brand` fills. Figma `Vibrant Labels/Dark/Vibrant Primary`.
    static let textOnBrand = Color(.vibrantLabelsDarkPrimary)
    /// Text on `surfaceInverse` fills. Figma `Backgrounds/Primary`.
    static let textOnInverse = Color(.backgroundsPrimary)

    // MARK: Borders & effects

    /// Hairline borders on `surface` (unselected day chip). Figma `Backgrounds/Secondary`.
    static let borderSubtle = Color(.backgroundsSecondary)
    /// Sheen painted over brand fills (progress bar). White in Figma.
    static let highlight = Color(.vibrantLabelsDarkPrimary)
}
