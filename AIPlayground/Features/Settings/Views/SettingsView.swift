//
//  SettingsView.swift
//  AIPlayground
//
//  The Settings sheet, opened from the weekly meal plan: a dark mode switch
//  and the button that resets the plan. Not in Figma — the whole layout is
//  assumed.
//

import DovetailRouter
import SwiftUI

struct SettingsView: View {
    let appearance: AppearanceSettings
    /// The sheet's own router: it shows the alert and dismisses the sheet.
    let router: Router
    /// Called after a confirmed reset, once the sheet is dismissed.
    let onReset: () -> Void

    /// The device's scheme until a choice is made, then the chosen one.
    @Environment(\.colorScheme) private var colorScheme
    /// Set once the reset is confirmed, and acted on when the sheet has gone.
    @State private var isResetConfirmed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.cardSectionGap) {
                Text("Settings")
                    .dsTextStyle(.title2)
                    .foregroundStyle(DSColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                darkModeRow

                Button("Reset meal plan", action: confirmReset)
                    .buttonStyle(.dsPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.top, DSSpacing.sectionGap)
            .padding(.bottom, DSSpacing.screenBottom)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(DSColor.backgroundCanvas)
        .toolbar(.hidden, for: .navigationBar)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        // A full-screen cover, the default in compact height, has no way out here.
        .presentationCompactAdaptation(.none)
        // The root's scheme doesn't reach into an open sheet.
        .preferredColorScheme(appearance.colorScheme)
        .accessibilityAction(.escape, router.dismissScreen)
        // Resetting while the sheet is still up removes the plan under it, which
        // cuts the dismissal short: the sheet hangs, then vanishes.
        .onDisappear {
            if isResetConfirmed { onReset() }
        }
    }

    private var darkModeRow: some View {
        Toggle(isOn: isDark) {
            Text("Dark mode")
                .dsTextStyle(.body)
                .foregroundStyle(DSColor.textPrimary)
        }
        .tint(DSColor.brand)
        .padding(DSSpacing.tilePadding)
        .background(DSColor.surfaceSubtle, in: RoundedRectangle(cornerRadius: DSRadius.m))
    }

    private var isDark: Binding<Bool> {
        Binding {
            appearance.isDark(deviceScheme: colorScheme)
        } set: { isDark in
            appearance.setDark(isDark)
        }
    }

    private func confirmReset() {
        router.showAlert(content: AlertContent(
            title: String(localized: "Reset meal plan?"),
            message: String(localized: "Your plan and answers will be deleted."),
            actions: [
                ButtonContent(label: String(localized: "Cancel"), role: .cancel) {},
                ButtonContent(label: String(localized: "Reset"), role: .destructive) {
                    isResetConfirmed = true
                    router.dismissScreen()
                },
            ]
        ))
    }
}

#Preview {
    @Previewable @State var appearance = AppearanceSettings()
    DovetailRouterView { router in
        SettingsView(appearance: appearance, router: router, onReset: {})
    }
}
