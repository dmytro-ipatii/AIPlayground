//
//  MealPrepFlowUITests.swift
//  AIPlaygroundUITests
//
//  Walks the five MealPrep screens the way a person would.
//

import CoreGraphics
import Foundation
import UIKit
import XCTest

final class MealPrepFlowUITests: XCTestCase {
    private let timeout: TimeInterval = 3
    /// A live appearance change reaches a running app within seconds on a freshly
    /// booted simulator.
    private let appearanceTimeout: TimeInterval = 15
    /// How long the Settings control gets to show the appearance once it has launched.
    private let controlTimeout: TimeInterval = 5
    /// One shimmer cycle on the budget screen: a 1.6 s sweep and a 1.4 s pause (`DSEffect`).
    private let shimmerCycle: TimeInterval = 3
    /// Lets a tile's selection animation finish before a screenshot.
    private let selectionAnimation: TimeInterval = 0.5

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAnsweringEveryQuestionCreatesTheMealPlan() {
        let app = launch()
        app.buttons["Create your meal plan"].tap()

        XCTAssertTrue(app.staticTexts["What’s your budget?"].waitForExistence(timeout: timeout))
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.staticTexts["Any dietary needs?"].waitForExistence(timeout: timeout))
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
        app.buttons["Veggie"].tap()
        XCTAssertTrue(app.buttons["Veggie"].isSelected)
        XCTAssertTrue(app.buttons["Continue"].isEnabled)
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.staticTexts["Any nutritional goals?"].waitForExistence(timeout: timeout))
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
        app.buttons["None"].tap()
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.staticTexts["Bon appetit!"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["BBQ Chicken Loaded Jackets"].exists)
        XCTAssertTrue(app.buttons["Monday"].isSelected)
    }

    @MainActor
    func testBackReturnsToThePreviousScreen() {
        let app = launch()
        app.buttons["Create your meal plan"].tap()
        XCTAssertTrue(app.staticTexts["What’s your budget?"].waitForExistence(timeout: timeout))
        app.buttons["Continue"].tap()
        XCTAssertTrue(app.staticTexts["Any dietary needs?"].waitForExistence(timeout: timeout))

        app.buttons["Back"].tap()
        XCTAssertTrue(app.staticTexts["What’s your budget?"].waitForExistence(timeout: timeout))
        app.buttons["Back"].tap()
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testDayChipsAndDayCardsStayInSync() {
        let app = launch()
        openMealPlan(in: app)

        app.buttons["Wednesday"].tap()
        XCTAssertTrue(app.staticTexts["Wednesday"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["Wednesday"].isSelected)

        app.staticTexts["Wednesday"].swipeLeft()
        XCTAssertTrue(app.buttons["Thursday"].wait(for: \.isSelected, toEqual: true, timeout: timeout))
    }

    /// The app follows the device appearance live: with the Lander on screen, the
    /// device switches to dark and the screen updates without a relaunch. Then the
    /// whole flow works in dark. Each screen is attached as a screenshot for visual
    /// review in the test report.
    ///
    /// A simulator that has been booted for a long time was seen to ignore
    /// `XCUIDevice` appearance changes. There the test is skipped, not failed, once
    /// Settings shows that the simulator didn't apply dark either.
    @MainActor
    func testAnsweringEveryQuestionInDarkModeCreatesTheMealPlan() throws {
        restoreAppearanceAfterTest()

        let app = launch()
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
        XCUIDevice.shared.appearance = .dark
        let lander = try waitForLanderCanvas(in: app, toShow: .dark)
        attach(lander.screenshot, named: "Dark 01 Lander")
        XCTAssertLessThan(
            lander.brightness, 0.1,
            "The Lander canvas stayed light although the device and Settings turned dark"
        )
        app.buttons["Create your meal plan"].tap()

        XCTAssertTrue(app.staticTexts["What’s your budget?"].waitForExistence(timeout: timeout))
        // The amount and "per week" form one accessibility element.
        let amount = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "per week")).firstMatch
        XCTAssertTrue(amount.waitForExistence(timeout: timeout))
        let shimmer = screenshotShowingShimmer(over: amount, in: app)
        attach(shimmer, named: "Dark 02 Budget")
        // The amount is white in dark, where Figma's `.screen` blend would hide the band.
        XCTAssertGreaterThan(
            greenPixelCount(in: shimmer, within: amount.frame), 20,
            "The green shimmer band never showed over the amount in dark mode"
        )
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.staticTexts["Any dietary needs?"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["Veggie"].waitForExistence(timeout: timeout))
        app.buttons["Veggie"].tap()
        XCTAssertTrue(app.buttons["Veggie"].isSelected)
        Thread.sleep(forTimeInterval: selectionAnimation)
        attach(app.screenshot(), named: "Dark 03 Dietary needs")
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.staticTexts["Any nutritional goals?"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["None"].waitForExistence(timeout: timeout))
        app.buttons["None"].tap()
        XCTAssertTrue(app.buttons["None"].isSelected)
        Thread.sleep(forTimeInterval: selectionAnimation)
        attach(app.screenshot(), named: "Dark 04 Nutritional goals")
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.staticTexts["Bon appetit!"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["BBQ Chicken Loaded Jackets"].exists)
        XCTAssertTrue(app.buttons["Monday"].isSelected)
        attach(app.screenshot(), named: "Dark 05 Weekly meal plan")
    }

    /// The counterpart of the dark test: nothing forces dark either. Like the dark
    /// test, it is skipped, not failed, on a simulator that ignores appearance changes.
    @MainActor
    func testTheLanderIsLightWhenTheDeviceIsLight() throws {
        restoreAppearanceAfterTest()
        XCUIDevice.shared.appearance = .light

        let app = launch()
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
        let lander = try waitForLanderCanvas(in: app, toShow: .light)
        XCTAssertGreaterThan(
            lander.brightness, 0.9,
            "The Lander canvas stayed dark although the device and Settings are light"
        )
    }

    // MARK: Helpers

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        return app
    }

    @MainActor
    private func attach(_ screenshot: XCUIScreenshot, named name: String) {
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// The appearance is simulator-wide: put the current one back after the test.
    @MainActor
    private func restoreAppearanceAfterTest() {
        let current = XCUIDevice.shared.appearance
        let previous = current == .unspecified ? XCUIDevice.Appearance.light : current
        addTeardownBlock { @MainActor in XCUIDevice.shared.appearance = previous }
    }

    /// Waits for the Lander canvas to show `appearance` once the device is set to it,
    /// and returns the last screenshot with the canvas brightness. The canvas pixel
    /// sits left of the artwork: #FDFFFB in light, black in dark, so it shows whether
    /// the app follows the device instead of forcing a scheme.
    ///
    /// When the canvas doesn't follow in time, Settings is the control. If Settings
    /// didn't follow either, the simulator ignored the change and the test is skipped.
    /// If it did, the app is at fault: the app is brought back, and the caller's
    /// assertion on the returned brightness fails.
    @MainActor
    private func waitForLanderCanvas(
        in app: XCUIApplication, toShow appearance: XCUIDevice.Appearance
    ) throws -> (screenshot: XCUIScreenshot, brightness: Double) {
        let shows = { (brightness: Double) in appearance == .dark ? brightness < 0.1 : brightness > 0.9 }
        let lander = waitForCanvas(in: app, pointsFromLeft: 12, timeout: appearanceTimeout, until: shows)
        guard !shows(lander.brightness) else { return lander }

        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        settings.launch()
        _ = settings.cells.firstMatch.waitForExistence(timeout: timeout)
        // The grouped-list background left of the cells: #F2F2F7 in light, black in dark.
        let control = waitForCanvas(in: settings, pointsFromLeft: 6, timeout: controlTimeout, until: shows)
        attach(control.screenshot, named: "Control: Settings")
        settings.terminate()
        guard shows(control.brightness) else {
            throw XCTSkip("The simulator didn't apply the \(appearance == .dark ? "dark" : "light") appearance; reboot it")
        }
        app.activate()
        return lander
    }

    /// Screenshots the app until the canvas pixel's brightness satisfies `matches`
    /// or `timeout` passes, and returns the last screenshot with its brightness.
    @MainActor
    private func waitForCanvas(
        in app: XCUIApplication, pointsFromLeft: CGFloat, timeout: TimeInterval,
        until matches: (Double) -> Bool
    ) -> (screenshot: XCUIScreenshot, brightness: Double) {
        let deadline = Date().addingTimeInterval(timeout)
        var screenshot = app.screenshot()
        var brightness = canvasBrightness(in: screenshot, pointsFromLeft: pointsFromLeft)
        while !matches(brightness), Date() < deadline {
            Thread.sleep(forTimeInterval: 0.5)
            screenshot = app.screenshot()
            brightness = canvasBrightness(in: screenshot, pointsFromLeft: pointsFromLeft)
        }
        return (screenshot, brightness)
    }

    /// Screenshots the app for one shimmer cycle and returns the frame with the most
    /// green inside `element`: the band mid-sweep over the white amount. With Reduce
    /// Motion on, the band rests in view, so every frame shows it.
    @MainActor
    private func screenshotShowingShimmer(over element: XCUIElement, in app: XCUIApplication) -> XCUIScreenshot {
        let frame = element.frame
        let deadline = Date().addingTimeInterval(shimmerCycle)
        var best = app.screenshot()
        var bestGreen = greenPixelCount(in: best, within: frame)
        while Date() < deadline {
            Thread.sleep(forTimeInterval: 0.2)
            let screenshot = app.screenshot()
            let green = greenPixelCount(in: screenshot, within: frame)
            if green > bestGreen {
                best = screenshot
                bestGreen = green
            }
        }
        return best
    }

    /// Pixels inside `rect` (points) that are clearly green.
    @MainActor
    private func greenPixelCount(in screenshot: XCUIScreenshot, within rect: CGRect) -> Int {
        let bytes = pixels(of: screenshot, in: rect)
        return stride(from: 0, to: bytes.count, by: 4).count(where: { i in
            let red = Int(bytes[i]), green = Int(bytes[i + 1]), blue = Int(bytes[i + 2])
            return green > 128 && green - red > 64 && green - blue > 64
        })
    }

    /// Largest RGB component (0–1) of the screenshot at mid-height,
    /// `pointsFromLeft` points from the left edge.
    @MainActor
    private func canvasBrightness(in screenshot: XCUIScreenshot, pointsFromLeft: CGFloat) -> Double {
        let point = CGRect(x: pointsFromLeft, y: screenshot.image.size.height / 2, width: 1, height: 1)
        let bytes = pixels(of: screenshot, in: point)
        guard !bytes.isEmpty else { return 1 }
        let brightest = stride(from: 0, to: bytes.count, by: 4).map { max(bytes[$0], bytes[$0 + 1], bytes[$0 + 2]) }.max() ?? 255
        return Double(brightest) / 255
    }

    /// RGBA8 sRGB bytes of the screenshot inside `rect`, given in points.
    @MainActor
    private func pixels(of screenshot: XCUIScreenshot, in rect: CGRect) -> [UInt8] {
        let image = screenshot.image
        guard let cgImage = image.cgImage, image.size.width > 0,
              let space = CGColorSpace(name: CGColorSpace.sRGB) else {
            XCTFail("Screenshot has no bitmap")
            return []
        }
        let scale = CGFloat(cgImage.width) / image.size.width
        let bounds = CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height)
        let pixelRect = CGRect(x: rect.minX * scale, y: rect.minY * scale,
                               width: rect.width * scale, height: rect.height * scale).integral.intersection(bounds)
        // `cropping(to:)` counts from the top left, like screen points.
        guard !pixelRect.isEmpty, let cropped = cgImage.cropping(to: pixelRect) else { return [] }
        let width = cropped.width, height = cropped.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: width * 4, space: space,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            context?.draw(cropped, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return bytes
    }

    @MainActor
    private func openMealPlan(in app: XCUIApplication) {
        app.buttons["Create your meal plan"].tap()
        app.buttons["Continue"].tap()
        app.buttons["None"].tap()
        app.buttons["Continue"].tap()
        app.buttons["None"].tap()
        app.buttons["Continue"].tap()
        XCTAssertTrue(app.staticTexts["Bon appetit!"].waitForExistence(timeout: timeout))
    }
}
