//
//  DesignSystemTokenTests.swift
//  AIPlaygroundTests
//
//  Pins the Swift token layer to the MealPrep Figma spec: semantic color roles
//  point at the right primitives, and the type ramp, spacing, radius and size
//  scales carry the Figma values.
//

import SwiftUI
import Testing
import UIKit
@testable import AIPlayground

@MainActor
struct DesignSystemTokenTests {

    // MARK: Colors

    @Test func semanticColorRolesPointAtTheirFigmaPrimitives() {
        let expectations: [(role: String, color: Color, primitive: String)] = [
            ("brand", DSColor.brand, "AccentsGreen"),
            ("backgroundCanvas", DSColor.backgroundCanvas, "BackgroundsCanvas"),
            ("backgroundBrand", DSColor.backgroundBrand, "AccentsGreen"),
            ("surface", DSColor.surface, "BackgroundsPrimary"),
            ("surfaceSubtle", DSColor.surfaceSubtle, "BackgroundsSecondary"),
            ("surfaceElevated", DSColor.surfaceElevated, "BackgroundsSecondaryElevated"),
            ("surfaceInverse", DSColor.surfaceInverse, "GraysBlack"),
            ("textPrimary", DSColor.textPrimary, "LabelsPrimary"),
            ("textSecondary", DSColor.textSecondary, "LabelsSecondary"),
            ("textDisabled", DSColor.textDisabled, "LabelsQuaternary"),
            ("textEmphasis", DSColor.textEmphasis, "LabelsVibrantPrimary"),
            ("textOnBrand", DSColor.textOnBrand, "VibrantLabelsDarkPrimary"),
            ("textOnInverse", DSColor.textOnInverse, "BackgroundsPrimary"),
            ("borderSubtle", DSColor.borderSubtle, "BackgroundsSecondary"),
            ("highlight", DSColor.highlight, "VibrantLabelsDarkPrimary"),
        ]
        for item in expectations {
            guard let primitive = UIColor(named: item.primitive) else {
                Issue.record("Missing primitive \(item.primitive)")
                continue
            }
            let expected = TestColor.rgba(primitive)
            let actual = TestColor.rgba(UIColor(item.color))
            #expect(abs(actual.red - expected.red) < 0.005, "\(item.role) red")
            #expect(abs(actual.green - expected.green) < 0.005, "\(item.role) green")
            #expect(abs(actual.blue - expected.blue) < 0.005, "\(item.role) blue")
            #expect(abs(actual.alpha - expected.alpha) < 0.005, "\(item.role) alpha")
        }
    }

    // MARK: Typography (Figma "Promo" ramp, rendered in SF Pro)

    @Test func typeRampMatchesFigma() {
        let ramp: [(name: String, style: DSTextStyle, size: CGFloat, weight: Font.Weight, relativeTo: Font.TextStyle)] = [
            ("display", .display, 96, .semibold, .largeTitle),
            ("hero", .hero, 48, .semibold, .largeTitle),
            ("title1", .title1, 40, .semibold, .largeTitle),
            ("title2", .title2, 32, .semibold, .title),
            ("title3", .title3, 24, .semibold, .title2),
            ("price", .price, 24, .medium, .title2),
            ("button", .button, 20, .semibold, .title3),
            ("subtitle", .subtitle, 20, .medium, .title3),
            ("bodyEmphasized", .bodyEmphasized, 16, .semibold, .callout),
            ("body", .body, 16, .medium, .callout),
            ("labelEmphasized", .labelEmphasized, 14, .semibold, .subheadline),
            ("label", .label, 14, .medium, .subheadline),
            ("caption", .caption, 12, .regular, .caption),
            ("emojiLarge", .emojiLarge, 40, .regular, .largeTitle),
            ("emojiMedium", .emojiMedium, 32, .regular, .title),
        ]
        for entry in ramp {
            #expect(entry.style.size == entry.size, "\(entry.name) size")
            #expect(entry.style.weight == entry.weight, "\(entry.name) weight")
            #expect(entry.style.relativeTo == entry.relativeTo, "\(entry.name) relativeTo")
        }
    }

    @Test func buttonTrackingIsTwoPercentOfTheRenderedSize() {
        #expect(DSTextStyle.button.tracking(forSize: 20) == 0.4)
        // Scales with Dynamic Type: tracking follows the scaled size.
        #expect(DSTextStyle.button.tracking(forSize: 30) == 0.6)
        #expect(DSTextStyle.body.tracking(forSize: 16) == 0)
    }

    // MARK: Spacing / radius / size

    @Test func spacingScaleMatchesFigma() {
        let scale: [CGFloat] = [DSSpacing.xxxs, DSSpacing.xxs, DSSpacing.xs, DSSpacing.s,
                                DSSpacing.m, DSSpacing.l, DSSpacing.xl, DSSpacing.xxl]
        let figma: [CGFloat] = [4, 8, 10, 12, 16, 20, 24, 28]
        #expect(scale == figma)
        #expect(DSSpacing.screenHorizontal == 20)
        #expect(DSSpacing.cardPadding == 24)
        #expect(DSSpacing.cardSectionGap == 28)
        #expect(DSSpacing.gridGap == 16)
    }

    @Test func radiusScaleMatchesFigma() {
        let scale: [CGFloat] = [DSRadius.s, DSRadius.m, DSRadius.l, DSRadius.xl]
        let figma: [CGFloat] = [12, 16, 20, 32]
        #expect(scale == figma)
    }

    @Test func componentSizesMatchFigma() {
        #expect(DSSize.buttonHeight == 72)
        #expect(DSSize.iconButton == 28)
        #expect(DSSize.iconGlyph == 20)
        #expect(DSSize.iconSmall == 16)
        #expect(DSSize.progressBarHeight == 20)
        #expect(DSSize.progressHighlightHeight == 6)
        #expect(DSSize.progressHighlightInsetX == 12)
        #expect(DSSize.progressHighlightInsetY == 3)
        #expect(DSSize.sliderTrackHeight == 16)
        #expect(DSSize.sliderThumb == 64)
        #expect(DSSize.dayChipHeight == 40)
        #expect(DSSize.tileHeight == 104)
        #expect(DSSize.skeletonLineHeight == 16)
        #expect(DSSize.borderHairline == 1)
    }

    // MARK: Screen layout (values measured on the five Figma frames)

    @Test func screenSpacingMatchesFigma() {
        #expect(DSSpacing.xxxl == 32)
        #expect(DSSpacing.xxxxl == 56)
        #expect(DSSpacing.screenTop == 20)       // status bar → first row
        #expect(DSSpacing.screenBottom == 24)    // primary button → home indicator
        #expect(DSSpacing.sectionGap == 32)      // day chips → day card
        #expect(DSSpacing.valueToControl == 56)  // "per week" → budget slider
        #expect(DSSpacing.carouselInset == 28)   // day card side margins
        #expect(DSSpacing.carouselGap == 12)     // gap between day cards
    }

    @Test func screenSizesMatchFigma() {
        #expect(DSSize.heroArtwork == 200)
        #expect(DSLayout.contentVerticalBias == 0.4)
        #expect(DSLayout.contentMinimumMargin == 24)
        #expect(DSLayout.tileColumns == 2)
    }

    @Test func shimmerMatchesFigma() {
        // "TextAnimationSliding" is a 104pt band over the 179pt-wide "€82".
        #expect(abs(DSEffect.shimmerBandWidthRatio - 104.0 / 179.0) < 0.0001)
    }

    @Test func everyIconResolvesFromTheCatalog() {
        for icon in DSIcon.allCases {
            #expect(UIImage(resource: icon.resource).size != .zero, "\(icon)")
        }
    }
}

@MainActor
struct DesignSystemBehaviorTests {

    // MARK: Progress bar

    @Test(arguments: [(-0.5, 0.0), (0.0, 0.0), (0.25, 0.25), (0.75, 0.75), (1.0, 1.0), (1.5, 1.0), (.nan, 0.0)])
    func progressIsClampedToZeroThroughOne(input: Double, expected: Double) {
        #expect(DSProgressBar.clamped(input) == expected)
    }

    // MARK: Slider (track 345 wide, thumb 64 — as in Figma)

    private let width: CGFloat = 345
    private let thumb: CGFloat = 64

    @Test func sliderLocationAtTravelEndsMapsToRangeBounds() {
        let lower = DSSliderMath.value(forLocation: thumb / 2, trackWidth: width, thumbSize: thumb, in: 20...200, step: nil)
        let upper = DSSliderMath.value(forLocation: width - thumb / 2, trackWidth: width, thumbSize: thumb, in: 20...200, step: nil)
        #expect(lower == 20)
        #expect(upper == 200)
    }

    @Test func sliderLocationBeyondTheTrackIsClamped() {
        #expect(DSSliderMath.value(forLocation: -100, trackWidth: width, thumbSize: thumb, in: 0...100, step: nil) == 0)
        #expect(DSSliderMath.value(forLocation: 1_000, trackWidth: width, thumbSize: thumb, in: 0...100, step: nil) == 100)
    }

    @Test func sliderMidpointMapsToMidValue() {
        let mid = DSSliderMath.value(forLocation: width / 2, trackWidth: width, thumbSize: thumb, in: 0...100, step: nil)
        #expect(abs(mid - 50) < 0.0001)
    }

    @Test func sliderSnapsToStep() {
        #expect(DSSliderMath.snapped(82.4, in: 0...200, step: 1) == 82)
        #expect(DSSliderMath.snapped(82.6, in: 0...200, step: 1) == 83)
        #expect(DSSliderMath.snapped(47, in: 0...100, step: 5) == 45)
        // Never snaps past the upper bound when the range isn't a multiple of the step.
        #expect(DSSliderMath.snapped(99, in: 0...99, step: 5) == 99)
        #expect(DSSliderMath.snapped(-3, in: 0...99, step: 5) == 0)
    }

    @Test func sliderThumbOffsetTracksValue() {
        #expect(DSSliderMath.thumbOffset(forValue: 0, trackWidth: width, thumbSize: thumb, in: 0...100) == 0)
        #expect(DSSliderMath.thumbOffset(forValue: 100, trackWidth: width, thumbSize: thumb, in: 0...100) == width - thumb)
        #expect(DSSliderMath.thumbOffset(forValue: 50, trackWidth: width, thumbSize: thumb, in: 0...100) == (width - thumb) / 2)
        #expect(DSSliderMath.thumbOffset(forValue: 500, trackWidth: width, thumbSize: thumb, in: 0...100) == width - thumb)
    }

    @Test func sliderDegenerateGeometryDoesNotCrash() {
        #expect(DSSliderMath.value(forLocation: 10, trackWidth: 20, thumbSize: thumb, in: 0...100, step: nil) == 0)
        #expect(DSSliderMath.thumbOffset(forValue: 50, trackWidth: 20, thumbSize: thumb, in: 0...100) == 0)
        #expect(DSSliderMath.thumbOffset(forValue: 5, trackWidth: width, thumbSize: thumb, in: 5...5) == 0)
    }

    // MARK: Vertical bias layout

    @Test func biasLayoutPlacesContentTwoFifthsDownTheFreeSpace() {
        // Figma dietary screen: 548pt between title and button, 344pt grid.
        let origin = DSVerticalBiasLayout.originY(available: 548, content: 344, bias: 0.4)
        #expect(abs(origin - 81.6) < 0.001)
    }

    @Test func biasLayoutPinsOverflowingContentToTheTop() {
        #expect(DSVerticalBiasLayout.originY(available: 100, content: 300, bias: 0.4) == 0)
    }

    @Test func biasLayoutMarginDoesNotMoveContentThatFits() {
        let origin = DSVerticalBiasLayout.originY(available: 548, content: 344, bias: 0.4, margin: 24)
        #expect(abs(origin - 81.6) < 0.001)
    }

    @Test func biasLayoutKeepsTheMarginWhenSpaceIsTight() {
        // Bias alone would leave 22.4pt above and 33.6pt below.
        #expect(DSVerticalBiasLayout.originY(available: 400, content: 344, bias: 0.4, margin: 24) == 24)
        // Bias alone would leave 0pt below.
        #expect(DSVerticalBiasLayout.originY(available: 400, content: 300, bias: 1, margin: 20) == 80)
    }

    @Test func biasLayoutClampsTheBias() {
        #expect(DSVerticalBiasLayout.originY(available: 300, content: 100, bias: 2) == 200)
        #expect(DSVerticalBiasLayout.originY(available: 300, content: 100, bias: -1) == 0)
    }

    // MARK: Shimmer

    @Test func shimmerSweepsThenRests() {
        #expect(DSShimmerMath.phase(at: 0, sweep: 2, pause: 1) == 0)
        #expect(DSShimmerMath.phase(at: 1, sweep: 2, pause: 1) == 0.5)
        #expect(DSShimmerMath.phase(at: 2.5, sweep: 2, pause: 1) == 1)
        #expect(DSShimmerMath.phase(at: 3.5, sweep: 2, pause: 1) == 0.25) // next cycle
    }

    @Test func shimmerBandStartsAndEndsOutsideTheText() {
        #expect(DSShimmerMath.bandOffset(phase: 0, width: 100, bandWidth: 50) == -50)
        #expect(DSShimmerMath.bandOffset(phase: 1, width: 100, bandWidth: 50) == 100)
    }
}
