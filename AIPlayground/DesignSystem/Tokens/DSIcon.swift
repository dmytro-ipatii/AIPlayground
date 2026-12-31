//
//  DSIcon.swift
//  AIPlayground
//
//  Icons of the MealPrep design system: the exact Figma SVGs, plus the assumed
//  ones Figma doesn't have, stored as template vectors in
//  `DesignSystem/Resources/DSIcons.xcassets` so color tokens tint them.
//

import SwiftUI

enum DSIcon: CaseIterable {
    /// Figma `chevron-big/chevron-big-left`: back navigation.
    case chevronBigLeft
    /// Figma `clock/clock-default`: preparation time.
    case clock
    /// Figma `user/user-user-03`: servings.
    case user
    /// Figma `cash`: price.
    case cash
    /// Not in Figma: opens Settings. Gear drawn in the stroke style of the
    /// Figma icons — assumed.
    case settings

    var resource: ImageResource {
        switch self {
        case .chevronBigLeft: .iconChevronBigLeft
        case .clock: .iconClock
        case .user: .iconUser
        case .cash: .iconCash
        case .settings: .iconSettings
        }
    }

    var image: Image {
        Image(resource)
    }
}
