//
//  DesignSystemResourceTests.swift
//  AIPlaygroundTests
//
//  Guards the primitive design tokens that live in asset catalogs against the
//  values in the MealPrep Figma file, in light and dark. If a color set is
//  renamed, removed or edited away from the design, these fail.
//

import CoreGraphics
import Testing
import UIKit
@testable import AIPlayground

@MainActor
struct DesignSystemResourceTests {

    /// An sRGB value (0–255) and alpha.
    private typealias RGBA = (red: Int, green: Int, blue: Int, alpha: Double)

    /// Figma variable → color set name → expected light and dark values.
    /// Figma only gives light values. Each dark value is the dark variant of the
    /// Apple system color the variable is named after (assumed). `nil` = fixed:
    /// dark expects the light value.
    private static let figmaColors: [(name: String, light: RGBA, dark: RGBA?)] = [
        // Accents/Green. Dark: systemGreen.
        ("AccentsGreen", (0x34, 0xC7, 0x59, 1), (0x30, 0xD1, 0x58, 1)),
        // Backgrounds/Primary. Dark: systemBackground.
        ("BackgroundsPrimary", (0xFF, 0xFF, 0xFF, 1), (0x00, 0x00, 0x00, 1)),
        // Backgrounds/Secondary. Dark: secondarySystemBackground.
        ("BackgroundsSecondary", (0xF2, 0xF2, 0xF7, 1), (0x1C, 0x1C, 0x1E, 1)),
        // Backgrounds/Secondary - Elevated. Dark: secondarySystemBackground at the elevated level.
        ("BackgroundsSecondaryElevated", (0xF2, 0xF2, 0xF7, 1), (0x2C, 0x2C, 0x2E, 1)),
        // Raw screen background. Dark: mirrors Backgrounds/Primary (systemBackground).
        ("BackgroundsCanvas", (0xFD, 0xFF, 0xFB, 1), (0x00, 0x00, 0x00, 1)),
        // Weekly plan background, not a Figma variable. Light: Accents/Green. Dark: deep brand green.
        ("BackgroundsBrand", (0x34, 0xC7, 0x59, 1), (0x15, 0x52, 0x28, 1)),
        // Labels/Primary. Dark: label.
        ("LabelsPrimary", (0x00, 0x00, 0x00, 1), (0xFF, 0xFF, 0xFF, 1)),
        // Labels/Secondary (#3c3c4399). Dark: secondaryLabel.
        ("LabelsSecondary", (0x3C, 0x3C, 0x43, 0.6), (0xEB, 0xEB, 0xF5, 0.6)),
        // Labels/Quaternary (#3c3c432e). Dark: quaternaryLabel.
        ("LabelsQuaternary", (0x3C, 0x3C, 0x43, 0.18), (0xEB, 0xEB, 0xF5, 0.157)),
        // Labels - Vibrant/Primary. Dark: white, like label.
        ("LabelsVibrantPrimary", (0x1A, 0x1A, 0x1A, 1), (0xFF, 0xFF, 0xFF, 1)),
        // Vibrant Labels/Dark/Vibrant Primary. Fixed: already the label on dark materials.
        ("VibrantLabelsDarkPrimary", (0xFF, 0xFF, 0xFF, 1), nil),
        // Grays/Black. Fixed, like Apple's grays.
        ("GraysBlack", (0x00, 0x00, 0x00, 1), nil),
    ]

    @Test func everyFigmaColorExistsWithItsExactValue() {
        for expected in Self.figmaColors {
            guard let color = UIColor(named: expected.name) else {
                Issue.record("Missing color set \(expected.name)")
                continue
            }
            let appearances: [(style: UIUserInterfaceStyle, label: String, value: RGBA)] = [
                (.light, "light", expected.light),
                (.dark, "dark", expected.dark ?? expected.light),
            ]
            for appearance in appearances {
                let actual = TestColor.rgba(color, style: appearance.style)
                let name = "\(expected.name) \(appearance.label)"
                #expect(TestColor.matches(actual.red, appearance.value.red), "\(name) red")
                #expect(TestColor.matches(actual.green, appearance.value.green), "\(name) green")
                #expect(TestColor.matches(actual.blue, appearance.value.blue), "\(name) blue")
                #expect(abs(actual.alpha - appearance.value.alpha) < 0.005, "\(name) alpha")
            }
        }
    }

    @Test func accentColorIsTheBrandGreen() throws {
        let accent = try #require(UIColor(named: "AccentColor"))
        let light = TestColor.rgba(accent)
        #expect(TestColor.matches(light.red, 0x34))
        #expect(TestColor.matches(light.green, 0xC7))
        #expect(TestColor.matches(light.blue, 0x59))
        // Dark: systemGreen, like Accents/Green.
        let dark = TestColor.rgba(accent, style: .dark)
        #expect(TestColor.matches(dark.red, 0x30))
        #expect(TestColor.matches(dark.green, 0xD1))
        #expect(TestColor.matches(dark.blue, 0x58))
    }

    @Test func landerArtworkHasATransparentBackgroundInDark() throws {
        let dark = try #require(UIImage(named: "LanderBag", in: .main,
                                        compatibleWith: UITraitCollection(userInterfaceStyle: .dark)))
        #expect(try TestImage.alpha(of: dark, atX: 0, y: 0) < 0.01, "dark corner is transparent")
        #expect(try TestImage.alpha(of: dark, atX: 0.5, y: 0.5) > 0.99, "dark centre is the bag")
        // Pixel (695, 142) of the 1254 px canvas: white background seen between the two
        // handles in the original. A cut-out that left white there would show a sliver.
        #expect(try TestImage.alpha(of: dark, atX: 695.5 / 1254, y: 142.5 / 1254) < 0.01,
                "dark gap between the handles is transparent")

        // Light keeps the original opaque artwork, so light mode doesn't change.
        let light = try #require(UIImage(named: "LanderBag", in: .main,
                                         compatibleWith: UITraitCollection(userInterfaceStyle: .light)))
        #expect(try TestImage.alpha(of: light, atX: 0, y: 0) > 0.99, "light corner is opaque")
    }

    @Test(arguments: ["IconChevronBigLeft", "IconClock", "IconUser", "IconCash", "IconSettings"])
    func iconExistsAsTintableTemplate(name: String) throws {
        let image = try #require(UIImage(named: name), "Missing icon \(name)")
        #expect(image.renderingMode == .alwaysTemplate, "\(name) must be a template so tokens can tint it")
    }
}

/// Test-only color helpers.
enum TestColor {
    /// Gamma-encoded sRGB components (0–1) of a catalog color in one appearance.
    static func rgba(_ color: UIColor, style: UIUserInterfaceStyle = .light) -> (red: Double, green: Double, blue: Double, alpha: Double) {
        let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
    }

    /// Component (0–1) equals an 8-bit value within one step.
    static func matches(_ component: Double, _ byte: Int) -> Bool {
        abs(component * 255 - Double(byte)) <= 1
    }
}

/// Test-only image helpers.
enum TestImage {
    struct NoBitmap: Error {}

    /// Alpha (0–1) of the pixel at a unit position (0…1 from the top left),
    /// drawn into our own RGBA8 context so the source's pixel format doesn't matter.
    static func alpha(of image: UIImage, atX unitX: Double, y unitY: Double) throws -> Double {
        guard let cgImage = image.cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { throw NoBitmap() }
        let x = min(Int(Double(cgImage.width) * unitX), cgImage.width - 1)
        let y = min(Int(Double(cgImage.height) * unitY), cgImage.height - 1)
        var pixel = [UInt8](repeating: 0, count: 4)
        let drawn = pixel.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8,
                                          bytesPerRow: 4, space: space,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            // Shift the image so pixel (x, y), counted from the top, lands on the context's only pixel.
            context.draw(cgImage, in: CGRect(x: -x, y: y - (cgImage.height - 1),
                                             width: cgImage.width, height: cgImage.height))
            return true
        }
        guard drawn else { throw NoBitmap() }
        return Double(pixel[3]) / 255
    }
}
