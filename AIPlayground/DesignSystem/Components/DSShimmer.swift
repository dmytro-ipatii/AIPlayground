//
//  DSShimmer.swift
//  AIPlayground
//
//  Figma "TextAnimationSliding": a brand-green band that sweeps across a view
//  (the budget amount), drawn only inside the view's own shape. With Reduce
//  Motion on, the band rests where Figma draws it.
//
//      Text("€82").dsTextStyle(.display).dsShimmer()
//

import SwiftUI

extension View {
    func dsShimmer() -> some View {
        modifier(DSShimmerModifier())
    }
}

private struct DSShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.overlay {
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                band(phase: reduceMotion
                     ? DSEffect.shimmerRestingPhase
                     : DSShimmerMath.phase(
                        at: timeline.date.timeIntervalSinceReferenceDate,
                        sweep: DSEffect.shimmerSweepDuration,
                        pause: DSEffect.shimmerPauseDuration
                     ))
            }
            .mask { content }
            .blendMode(DSEffect.brandShimmerBlendMode(for: colorScheme))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func band(phase: Double) -> some View {
        GeometryReader { proxy in
            let bandWidth = proxy.size.width * DSEffect.shimmerBandWidthRatio
            DSEffect.brandShimmer
                .frame(width: bandWidth)
                .offset(x: DSShimmerMath.bandOffset(phase: phase, width: proxy.size.width, bandWidth: bandWidth))
        }
    }
}

/// Pure timing and geometry of the shimmer.
enum DSShimmerMath {
    /// 0…1 progress of the sweep at a point in time: the band sweeps for
    /// `sweep` seconds, then waits off the trailing edge for `pause` seconds.
    static func phase(at time: TimeInterval, sweep: TimeInterval, pause: TimeInterval) -> Double {
        guard sweep > 0 else { return 1 }
        let elapsed = time.truncatingRemainder(dividingBy: sweep + max(pause, 0))
        return min(elapsed / sweep, 1)
    }

    /// Leading offset of the band: fully before the content at 0, fully after it at 1.
    static func bandOffset(phase: Double, width: CGFloat, bandWidth: CGFloat) -> CGFloat {
        CGFloat(phase) * (width + bandWidth) - bandWidth
    }
}

#Preview {
    Text(82, format: .currency(code: "EUR").precision(.fractionLength(0)))
        .dsTextStyle(.display)
        .foregroundStyle(DSColor.textEmphasis)
        .dsShimmer()
        .padding(DSSpacing.xl)
        .background(DSColor.backgroundCanvas)
}
