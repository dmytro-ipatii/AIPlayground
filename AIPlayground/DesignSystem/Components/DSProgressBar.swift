//
//  DSProgressBar.swift
//  AIPlayground
//
//  Figma component "LoadingBar" (Status=25% / 50% / 75%), generalised to any
//  progress from 0 to 1.
//

import SwiftUI

struct DSProgressBar: View {
    /// Fraction complete, 0…1. Values outside the range are clamped.
    let progress: Double

    /// Clamps any input (including NaN/∞) to 0…1.
    static func clamped(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(max(value, 0), 1)
    }

    var body: some View {
        let fraction = Self.clamped(progress)

        Capsule()
            .fill(DSColor.surfaceSubtle)
            .frame(height: DSSize.progressBarHeight)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    fill(width: proxy.size.width * fraction)
                }
            }
            .animation(DSEffect.animation, value: fraction)
            .accessibilityElement()
            .accessibilityLabel(Text("Progress"))
            .accessibilityValue(Text(fraction, format: .percent.precision(.fractionLength(0))))
    }

    private func fill(width: CGFloat) -> some View {
        Capsule()
            .fill(DSColor.brand)
            .overlay(alignment: .top) {
                if width > DSSize.progressHighlightInsetX * 2 {
                    Capsule()
                        .fill(DSColor.highlight)
                        .frame(height: DSSize.progressHighlightHeight)
                        .padding(.horizontal, DSSize.progressHighlightInsetX)
                        .padding(.top, DSSize.progressHighlightInsetY)
                        .opacity(DSEffect.highlightOpacity)
                        .blendMode(DSEffect.highlightBlendMode)
                }
            }
            .clipShape(Capsule())
            .frame(width: width)
    }
}

#Preview {
    VStack(spacing: DSSpacing.l) {
        DSProgressBar(progress: 0.25)
        DSProgressBar(progress: 0.5)
        DSProgressBar(progress: 0.75)
    }
    .padding(DSSpacing.screenHorizontal)
}
