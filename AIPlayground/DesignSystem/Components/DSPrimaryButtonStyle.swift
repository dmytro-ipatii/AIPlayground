//
//  DSPrimaryButtonStyle.swift
//  AIPlayground
//
//  Figma component "Button" (State=Default / Disabled). The state follows the
//  environment, so `.disabled(true)` gives the Disabled variant.
//
//      Button("Continue") { … }
//          .buttonStyle(.dsPrimary)
//

import SwiftUI

struct DSPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: DSTextStyle.button.relativeTo) private var minHeight = DSSize.buttonHeight

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .dsTextStyle(.button)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? DSColor.textOnBrand : DSColor.textDisabled)
            .padding(.horizontal, DSSpacing.xl)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(isEnabled ? DSColor.brand : DSColor.surfaceSubtle, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? DSEffect.pressedOpacity : 1)
            .animation(DSEffect.animation, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == DSPrimaryButtonStyle {
    /// MealPrep primary button: full-width brand capsule.
    static var dsPrimary: DSPrimaryButtonStyle { DSPrimaryButtonStyle() }
}

#Preview {
    VStack(spacing: DSSpacing.l) {
        Button("Continue") {}
            .buttonStyle(.dsPrimary)
        Button("Continue") {}
            .buttonStyle(.dsPrimary)
            .disabled(true)
        Button("Create your meal plan") {}
            .buttonStyle(.dsPrimary)
    }
    .padding(DSSpacing.screenHorizontal)
}
