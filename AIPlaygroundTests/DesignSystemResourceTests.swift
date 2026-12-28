//
//  DesignSystemResourceTests.swift
//  AIPlaygroundTests
//
//  Guards the primitive design tokens that live in asset catalogs against the
//  values in the MealPrep Figma file. If a color set is renamed, removed or
//  edited away from the design, these fail.
//

import Testing
import UIKit
@testable import AIPlayground

@MainActor
struct DesignSystemResourceTests {

    /// Figma variable → color set name → expected sRGB value (0–255) and alpha.
    private static let figmaColors: [(name: String, red: Int, green: Int, blue: Int, alpha: Double)] = [
        ("AccentsGreen", 0x34, 0xC7, 0x59, 1),                // Accents/Green
        ("BackgroundsPrimary", 0xFF, 0xFF, 0xFF, 1),          // Backgrounds/Primary
        ("BackgroundsSecondary", 0xF2, 0xF2, 0xF7, 1),        // Backgrounds/Secondary
        ("BackgroundsSecondaryElevated", 0xF2, 0xF2, 0xF7, 1),// Backgrounds/Secondary - Elevated
        ("BackgroundsCanvas", 0xFD, 0xFF, 0xFB, 1),           // raw screen background
        ("LabelsPrimary", 0x00, 0x00, 0x00, 1),               // Labels/Primary
        ("LabelsSecondary", 0x3C, 0x3C, 0x43, 0.6),           // Labels/Secondary (#3c3c4399)
        ("LabelsQuaternary", 0x3C, 0x3C, 0x43, 0.18),         // Labels/Quaternary (#3c3c432e)
        ("LabelsVibrantPrimary", 0x1A, 0x1A, 0x1A, 1),        // Labels - Vibrant/Primary
        ("VibrantLabelsDarkPrimary", 0xFF, 0xFF, 0xFF, 1),    // Vibrant Labels/Dark/Vibrant Primary
        ("GraysBlack", 0x00, 0x00, 0x00, 1),                  // Grays/Black
    ]

    @Test func everyFigmaColorExistsWithItsExactValue() {
        for expected in Self.figmaColors {
            guard let color = UIColor(named: expected.name) else {
                Issue.record("Missing color set \(expected.name)")
                continue
            }
            let actual = TestColor.rgba(color)
            #expect(TestColor.matches(actual.red, expected.red), "\(expected.name) red")
            #expect(TestColor.matches(actual.green, expected.green), "\(expected.name) green")
            #expect(TestColor.matches(actual.blue, expected.blue), "\(expected.name) blue")
            #expect(abs(actual.alpha - expected.alpha) < 0.005, "\(expected.name) alpha")
        }
    }

    @Test func accentColorIsTheBrandGreen() throws {
        let accent = try #require(UIColor(named: "AccentColor"))
        let actual = TestColor.rgba(accent)
        #expect(TestColor.matches(actual.red, 0x34))
        #expect(TestColor.matches(actual.green, 0xC7))
        #expect(TestColor.matches(actual.blue, 0x59))
    }

    @Test(arguments: ["IconChevronBigLeft", "IconClock", "IconUser", "IconCash"])
    func iconExistsAsTintableTemplate(name: String) throws {
        let image = try #require(UIImage(named: name), "Missing icon \(name)")
        #expect(image.renderingMode == .alwaysTemplate, "\(name) must be a template so tokens can tint it")
    }
}

/// Test-only color helpers.
enum TestColor {
    static func rgba(_ color: UIColor) -> (red: Double, green: Double, blue: Double, alpha: Double) {
        let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
    }

    /// Component (0–1) equals an 8-bit value within one step.
    static func matches(_ component: Double, _ byte: Int) -> Bool {
        abs(component * 255 - Double(byte)) <= 1
    }
}
