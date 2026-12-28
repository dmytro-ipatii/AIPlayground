//
//  DSSlider.swift
//  AIPlayground
//
//  Figma "Slider" (budget screen): a 16pt track with a 64pt round thumb.
//  The visuals are custom; accessibility is delegated to a system `Slider`.
//

import SwiftUI

struct DSSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double?

    init(value: Binding<Double>, in range: ClosedRange<Double>, step: Double? = nil) {
        _value = value
        self.range = range
        self.step = step
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(DSColor.surfaceSubtle)
                    .frame(height: DSSize.sliderTrackHeight)

                Circle()
                    .fill(DSColor.surfaceElevated)
                    .frame(width: DSSize.sliderThumb, height: DSSize.sliderThumb)
                    .offset(x: DSSliderMath.thumbOffset(
                        forValue: value, trackWidth: width, thumbSize: DSSize.sliderThumb, in: range
                    ))
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        value = DSSliderMath.value(
                            forLocation: gesture.location.x,
                            trackWidth: width,
                            thumbSize: DSSize.sliderThumb,
                            in: range,
                            step: step
                        )
                    }
            )
        }
        .frame(height: DSSize.sliderThumb)
        .accessibilityRepresentation {
            if let step {
                Slider(value: $value, in: range, step: step)
            } else {
                Slider(value: $value, in: range)
            }
        }
    }
}

/// Pure geometry ↔ value mapping for `DSSlider`. The thumb's centre travels
/// from `thumbSize / 2` to `trackWidth - thumbSize / 2`.
enum DSSliderMath {

    static func value(
        forLocation location: CGFloat,
        trackWidth: CGFloat,
        thumbSize: CGFloat,
        in range: ClosedRange<Double>,
        step: Double?
    ) -> Double {
        let travel = trackWidth - thumbSize
        guard travel > 0 else { return range.lowerBound }
        let fraction = min(max((location - thumbSize / 2) / travel, 0), 1)
        let raw = range.lowerBound + Double(fraction) * (range.upperBound - range.lowerBound)
        return snapped(raw, in: range, step: step)
    }

    /// Clamps to the range and rounds to the nearest step, never past the upper bound.
    static func snapped(_ value: Double, in range: ClosedRange<Double>, step: Double?) -> Double {
        let clamped = min(max(value, range.lowerBound), range.upperBound)
        guard let step, step > 0 else { return clamped }
        let stepped = range.lowerBound + ((clamped - range.lowerBound) / step).rounded() * step
        return min(stepped, range.upperBound)
    }

    /// Leading offset of the thumb for a value.
    static func thumbOffset(
        forValue value: Double,
        trackWidth: CGFloat,
        thumbSize: CGFloat,
        in range: ClosedRange<Double>
    ) -> CGFloat {
        let travel = max(trackWidth - thumbSize, 0)
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        let fraction = (min(max(value, range.lowerBound), range.upperBound) - range.lowerBound) / span
        return CGFloat(fraction) * travel
    }
}

#Preview {
    @Previewable @State var budget = 82.0
    VStack(spacing: DSSpacing.l) {
        Text(budget, format: .currency(code: "EUR").precision(.fractionLength(0)))
            .dsTextStyle(.display)
            .foregroundStyle(DSColor.textEmphasis)
        DSSlider(value: $budget, in: 20...200, step: 1)
    }
    .padding(DSSpacing.xl)
    .background(DSColor.backgroundCanvas)
}
