//
//  MealPrepFlowUITests.swift
//  AIPlaygroundUITests
//
//  Walks the five MealPrep screens and the Settings sheet the way a person would.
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
    /// Lets the sheet settle at its detent before a screenshot or a swipe.
    private let sheetAnimation: TimeInterval = 0.7
    /// Lets a rotation finish before a screenshot.
    private let rotationAnimation: TimeInterval = 1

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

    // MARK: Settings

    @MainActor
    func testCancellingAResetKeepsTheMealPlan() {
        let app = launch()
        openMealPlan(in: app)
        openSettings(in: app)
        XCTAssertTrue(app.switches["Dark mode"].exists)

        app.buttons["Reset meal plan"].tap()
        let alert = app.alerts["Reset meal plan?"]
        XCTAssertTrue(alert.waitForExistence(timeout: timeout))
        attach(app.screenshot(), named: "Reset alert")
        alert.buttons["Cancel"].tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["Settings"].exists)

        closeSettings(in: app)
        XCTAssertTrue(app.staticTexts["Bon appetit!"].isHittable)
    }

    @MainActor
    func testResettingShowsTheLanderAndClearsTheAnswers() {
        let app = launch()
        openMealPlan(in: app)
        openSettings(in: app)

        app.buttons["Reset meal plan"].tap()
        let alert = app.alerts["Reset meal plan?"]
        XCTAssertTrue(alert.waitForExistence(timeout: timeout))
        alert.buttons["Reset"].tap()

        let start = app.buttons["Create your meal plan"]
        XCTAssertTrue(start.waitForExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["Settings"].waitForNonExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["Bon appetit!"].waitForNonExistence(timeout: timeout))
        XCTAssertFalse(alert.exists)
        XCTAssertTrue(start.wait(for: \.isHittable, toEqual: true, timeout: timeout))
        attach(app.screenshot(), named: "Lander after reset")

        start.tap()
        XCTAssertTrue(app.staticTexts["What’s your budget?"].waitForExistence(timeout: timeout))
        app.buttons["Continue"].tap()
        XCTAssertTrue(app.staticTexts["Any dietary needs?"].waitForExistence(timeout: timeout))
        XCTAssertFalse(app.buttons["None"].isSelected)
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
    }

    /// The switch recolors the open sheet and the plan behind it, both ways.
    @MainActor
    func testTheDarkModeSwitchRecolorsTheSheetAndThePlan() {
        let app = launch(appearance: "light")
        openMealPlan(in: app)
        assertPlanBackground(in: app, isDark: false)
        attach(app.screenshot(), named: "Plan light")

        openSettings(in: app)
        assertSheetCanvas(in: app, isDark: false)
        attach(app.screenshot(), named: "Settings light")

        setDarkMode(true, in: app)
        assertSheetCanvas(in: app, isDark: true)
        attach(app.screenshot(), named: "Settings dark")
        closeSettings(in: app)
        assertPlanBackground(in: app, isDark: true)
        attach(app.screenshot(), named: "Plan dark")

        openSettings(in: app)
        setDarkMode(false, in: app)
        assertSheetCanvas(in: app, isDark: false)
        closeSettings(in: app)
        assertPlanBackground(in: app, isDark: false)
    }

    /// The relaunches leave out `-appearance`, so the app reads the saved choice.
    /// One of the two choices differs from the device, whichever it is set to.
    @MainActor
    func testTheChosenAppearanceIsRememberedAfterARelaunch() {
        var app = launch(appearance: "light")
        openMealPlan(in: app)
        openSettings(in: app)
        setDarkMode(true, in: app)

        app = launch(appearance: nil)
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
        let dark = waitForCanvas(in: app, pointsFromLeft: 12, timeout: controlTimeout) { $0 < 0.1 }
        XCTAssertLessThan(dark.brightness, 0.1, "The saved dark appearance was not applied")

        openMealPlan(in: app)
        openSettings(in: app)
        setDarkMode(false, in: app)

        app = launch(appearance: nil)
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
        let light = waitForCanvas(in: app, pointsFromLeft: 12, timeout: controlTimeout) { $0 > 0.9 }
        XCTAssertGreaterThan(light.brightness, 0.9, "The saved light appearance was not applied")
    }

    @MainActor
    func testSettingsOpensHalfHeightAndExpands() {
        let app = launch()
        openMealPlan(in: app)
        openSettings(in: app)
        let heading = app.staticTexts["Settings"]
        XCTAssertGreaterThan(heading.frame.minY, app.frame.height * 0.4)

        let start = heading.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -400)),
                    withVelocity: .fast, thenHoldForDuration: 0)
        Thread.sleep(forTimeInterval: sheetAnimation)
        attach(app.screenshot(), named: "Settings expanded")
        XCTAssertLessThan(heading.frame.minY, app.frame.height * 0.25)
    }

    /// In compact height a sheet can turn into a full-screen cover, which has no way
    /// out here, so this checks that the sheet can still be swiped away.
    @MainActor
    func testSettingsCanBeSwipedAwayInLandscape() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch()
        openMealPlan(in: app)
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: true, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
        attach(XCUIScreen.main.screenshot(), named: "Plan landscape")

        openSettings(in: app)
        attach(XCUIScreen.main.screenshot(), named: "Settings landscape")
        closeSettings(in: app)
        XCTAssertTrue(app.staticTexts["Bon appetit!"].isHittable)
    }

    /// At the largest text size the sheet scrolls, so the reset stays reachable, and
    /// the plan still shows the day's meal under the taller header.
    @MainActor
    func testThePlanAndSettingsWorkAtTheLargestTextSize() {
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        openMealPlan(in: app)
        attach(app.screenshot(), named: "Plan largest text")
        let monday = app.staticTexts["Monday"]
        XCTAssertTrue(monday.isHittable)

        openSettings(in: app)
        attach(app.screenshot(), named: "Settings largest text")
        XCTAssertTrue(app.switches["Dark mode"].isHittable)
        app.buttons["Reset meal plan"].tap()
        XCTAssertTrue(app.alerts["Reset meal plan?"].waitForExistence(timeout: timeout))
    }

    /// Two rounds, so the second reset starts from a flow that was reset before.
    @MainActor
    func testEveryResetBringsBackTheDefaultAnswersAndKeepsTheAppearance() {
        let app = launch(appearance: "light")
        app.buttons["Create your meal plan"].tap()
        let amount = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "per week")).firstMatch
        XCTAssertTrue(amount.waitForExistence(timeout: timeout))

        for round in 1...2 {
            XCTAssertTrue(amount.label.hasPrefix("82"), "Round \(round) started at \(amount.label)")
            // Drags the thumb, which rests at (82 - 20) / 180 of the track, to the right.
            let slider = app.sliders["Weekly budget"]
            slider.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: 0.5)).press(
                forDuration: 0.05, thenDragTo: slider.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5))
            )
            XCTAssertFalse(amount.label.hasPrefix("82"), "The slider did not move")
            app.buttons["Continue"].tap()

            XCTAssertTrue(app.buttons["Veggie"].waitForExistence(timeout: timeout))
            XCTAssertFalse(app.buttons["Veggie"].isSelected, "Round \(round) kept a dietary need")
            XCTAssertFalse(app.buttons["Continue"].isEnabled)
            app.buttons["Veggie"].tap()
            app.buttons["Continue"].tap()

            XCTAssertTrue(app.buttons["Low salt"].waitForExistence(timeout: timeout))
            XCTAssertFalse(app.buttons["Low salt"].isSelected, "Round \(round) kept a goal")
            XCTAssertFalse(app.buttons["Continue"].isEnabled)
            app.buttons["Low salt"].tap()
            app.buttons["Continue"].tap()

            XCTAssertTrue(app.staticTexts["Bon appetit!"].waitForExistence(timeout: timeout))
            XCTAssertTrue(app.buttons["Monday"].isSelected, "Round \(round) kept the selected day")
            app.buttons["Wednesday"].tap()

            openSettings(in: app)
            if round == 1 {
                setDarkMode(true, in: app)
            } else {
                XCTAssertEqual(app.switches["Dark mode"].value as? String, "1", "The reset lost the appearance")
            }
            confirmReset(in: app)

            let lander = waitForCanvas(in: app, pointsFromLeft: 12, timeout: controlTimeout) { $0 < 0.1 }
            XCTAssertLessThan(lander.brightness, 0.1, "The Lander is not dark after reset \(round)")
            app.buttons["Create your meal plan"].tap()
            XCTAssertTrue(amount.waitForExistence(timeout: timeout))
            let budget = waitForCanvas(in: app, pointsFromLeft: 12, timeout: controlTimeout) { $0 < 0.1 }
            XCTAssertLessThan(budget.brightness, 0.1, "The budget screen is not dark after reset \(round)")
        }
        XCTAssertTrue(amount.label.hasPrefix("82"), "The second reset left \(amount.label)")
        app.buttons["Back"].tap()
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
    }

    /// Only a confirmed reset may act when the sheet's content disappears, so
    /// nothing else that redraws or removes the sheet may lose the plan.
    @MainActor
    func testAnUnconfirmedResetSurvivesRotationBackgroundingExpandingAndReopening() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch()
        openMealPlan(in: app)
        app.buttons["Wednesday"].tap()
        openSettings(in: app)

        app.buttons["Reset meal plan"].tap()
        let alert = app.alerts["Reset meal plan?"]
        XCTAssertTrue(alert.waitForExistence(timeout: timeout))
        XCUIDevice.shared.orientation = .landscapeLeft
        Thread.sleep(forTimeInterval: rotationAnimation)
        XCTAssertTrue(alert.exists, "Rotating dropped the alert")
        sendToBackgroundAndBack(app)
        XCTAssertTrue(alert.waitForExistence(timeout: timeout), "Backgrounding dropped the alert")
        alert.buttons["Cancel"].tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: timeout))

        XCUIDevice.shared.orientation = .portrait
        Thread.sleep(forTimeInterval: rotationAnimation)
        let heading = app.staticTexts["Settings"]
        XCTAssertTrue(heading.exists, "Rotating closed the sheet")
        let start = heading.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -400)),
                    withVelocity: .fast, thenHoldForDuration: 0)
        Thread.sleep(forTimeInterval: sheetAnimation)
        sendToBackgroundAndBack(app)
        XCTAssertTrue(heading.waitForExistence(timeout: timeout))
        closeSettings(in: app)
        XCTAssertTrue(app.staticTexts["Bon appetit!"].isHittable)
        XCTAssertTrue(app.buttons["Wednesday"].isSelected, "The plan was rebuilt")

        for _ in 1...2 {
            openSettings(in: app)
            XCTAssertTrue(app.buttons["Reset meal plan"].isHittable)
            closeSettings(in: app)
        }
        XCTAssertTrue(app.staticTexts["Bon appetit!"].isHittable)
        XCTAssertFalse(app.buttons["Create your meal plan"].exists)
    }

    @MainActor
    func testTheSwitchFollowsTheDeviceUntilItIsUsed() throws {
        restoreAppearanceAfterTest()
        XCUIDevice.shared.appearance = .light
        let app = launch()
        XCTAssertTrue(app.buttons["Create your meal plan"].waitForExistence(timeout: timeout))
        let lander = try waitForLanderCanvas(in: app, toShow: .light)
        XCTAssertGreaterThan(lander.brightness, 0.9)
        openMealPlan(in: app)
        openSettings(in: app)
        let darkMode = app.switches["Dark mode"]
        XCTAssertEqual(darkMode.value as? String, "0")

        XCUIDevice.shared.appearance = .dark
        XCTAssertTrue(darkMode.wait(for: \.value.asString, toEqual: "1", timeout: appearanceTimeout))
        assertSheetCanvas(in: app, isDark: true)

        // Once used, the choice wins over the device.
        setDarkMode(false, in: app)
        XCUIDevice.shared.appearance = .light
        XCUIDevice.shared.appearance = .dark
        assertSheetCanvas(in: app, isDark: false)
        XCTAssertEqual(darkMode.value as? String, "0")
        closeSettings(in: app)
        assertPlanBackground(in: app, isDark: false)
    }

    @MainActor
    func testTheDayCardScrollsInLandscape() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch(textSize: "UICTContentSizeCategoryL")
        openMealPlan(in: app)
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: true, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
        attach(XCUIScreen.main.screenshot(), named: "Plan landscape before scroll")

        let day = app.staticTexts["Monday"]
        XCTAssertTrue(day.isHittable, "The day card is not visible")
        // Drags from the day's name to the top of the screen, a few times at most.
        let recipe = app.staticTexts["Recipe"].firstMatch
        for _ in 1...4 where !(recipe.exists && recipe.isHittable) {
            let start = day.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            guard day.isHittable else { break }
            start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -200)),
                        withVelocity: .slow, thenHoldForDuration: 0)
            Thread.sleep(forTimeInterval: sheetAnimation)
        }
        attach(XCUIScreen.main.screenshot(), named: "Plan landscape after scroll")
        XCTAssertTrue(recipe.isHittable, "The card did not scroll to the recipe; day top \(day.frame.minY)")
    }

    /// The gear is the only way into Settings, so it has to stay on screen.
    @MainActor
    func testTheGearStaysOnScreenInLandscapeAtTheLargestTextSize() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        openMealPlan(in: app)
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: true, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
        attach(XCUIScreen.main.screenshot(), named: "Gear landscape largest text")
        let gear = app.buttons["Settings"]
        XCTAssertGreaterThanOrEqual(gear.frame.minY, 0, "The gear is cut off at the top: \(gear.frame)")
    }

    /// The header leaves no useful room for the day card at these sizes, so the
    /// whole plan scrolls: the gear is fully visible at the start, and the card is
    /// reached by scrolling, down to its last section and back.
    @MainActor
    func testTheDayCardIsReachedByScrollingInLandscapeAtAnAccessibilityTextSize() {
        assertThePlanScrollsInLandscape(textSize: "UICTContentSizeCategoryAccessibilityXL", name: "accessibility XL")
    }

    @MainActor
    func testTheDayCardIsReachedByScrollingInLandscapeAtTheLargestTextSize() {
        assertThePlanScrollsInLandscape(textSize: "UICTContentSizeCategoryAccessibilityXXXL", name: "accessibility XXXL")
    }

    /// Chips and cards stay in sync in the scrolling plan, and the selected day
    /// survives the rotation that switches between the two layouts.
    @MainActor
    func testDayChipsAndDayCardsStayInSyncWhenThePlanScrolls() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        openMealPlan(in: app)
        app.buttons["Tuesday"].tap()
        XCTAssertTrue(app.buttons["Tuesday"].wait(for: \.isSelected, toEqual: true, timeout: timeout))

        rotateToLandscape(app)
        XCTAssertTrue(app.buttons["Tuesday"].isSelected, "Rotating lost the selected day")
        scrollPlan(in: app, up: true)
        assertDayCardIsCentred("Tuesday", in: app)

        scrollPlan(in: app, up: false)
        app.buttons["Wednesday"].tap()
        XCTAssertTrue(app.buttons["Wednesday"].wait(for: \.isSelected, toEqual: true, timeout: timeout))
        scrollPlan(in: app, up: true)
        assertDayCardIsCentred("Wednesday", in: app)

        app.staticTexts["Wednesday"].swipeLeft()
        XCTAssertTrue(app.buttons["Thursday"].wait(for: \.isSelected, toEqual: true, timeout: timeout))
        assertDayCardIsCentred("Thursday", in: app)

        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: false, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
        XCTAssertTrue(app.buttons["Thursday"].isSelected, "Rotating back lost the selected day")
        assertDayCardIsCentred("Thursday", in: app)
    }

    /// At large text sizes the chips are a row that scrolls to the selected day.
    @MainActor
    func testTheChipRowFollowsTheSelectedDayAtTheLargestTextSize() {
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        openMealPlan(in: app)
        for day in ["Monday", "Tuesday", "Wednesday", "Thursday"] {
            app.staticTexts[day].swipeLeft()
            Thread.sleep(forTimeInterval: sheetAnimation)
        }
        let friday = app.buttons["Friday"]
        XCTAssertTrue(friday.wait(for: \.isSelected, toEqual: true, timeout: timeout))
        XCTAssertGreaterThan(friday.frame.minX, 0)
        XCTAssertLessThan(friday.frame.maxX, app.frame.width, "The Friday chip is off screen: \(friday.frame)")
    }

    /// Rotating can replace the chip row, which must not go back to Monday.
    @MainActor
    func testTheChipRowKeepsShowingTheSelectedDayAfterRotating() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        openMealPlan(in: app)
        app.buttons["Sunday"].tap()
        let sunday = app.buttons["Sunday"]
        XCTAssertTrue(sunday.wait(for: \.isSelected, toEqual: true, timeout: timeout))
        Thread.sleep(forTimeInterval: sheetAnimation)
        assertIsOnScreen(sunday, in: app)

        rotateToLandscape(app)
        // The header fills the screen here, so the page scrolls to the chips.
        scrollPlan(in: app, up: true)
        XCTAssertTrue(sunday.isSelected)
        assertIsOnScreen(sunday, in: app)

        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: false, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
        attach(XCUIScreen.main.screenshot(), named: "Plan largest text after rotating")
        XCTAssertTrue(sunday.isSelected)
        assertIsOnScreen(sunday, in: app)
        assertDayCardIsCentred("Sunday", in: app)
    }

    /// The scrolling chip row first appears here with the day already selected.
    @MainActor
    func testTheChipRowShowsADaySelectedInLandscape() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        rotateToLandscape(app)
        openMealPlan(in: app)
        let sunday = app.buttons["Sunday"]
        sunday.tap()
        XCTAssertTrue(sunday.wait(for: \.isSelected, toEqual: true, timeout: timeout))

        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: false, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
        attach(XCUIScreen.main.screenshot(), named: "Plan largest text from landscape")
        XCTAssertTrue(sunday.isSelected)
        assertIsOnScreen(sunday, in: app)
        assertDayCardIsCentred("Sunday", in: app)
    }

    /// The title takes one line in landscape and has to wrap in portrait, where a
    /// truncated title would stay one line tall.
    @MainActor
    func testTheTitleWrapsInPortraitAtTheLargestTextSize() {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        openMealPlan(in: app)
        let title = app.staticTexts["Bon appetit!"]
        let portraitHeight = title.frame.height
        assertIsOnScreen(app.buttons["Settings"], in: app)
        XCTAssertTrue(app.staticTexts["Monday"].isHittable, "The wrapped title hides the day card")

        rotateToLandscape(app)
        assertIsOnScreen(app.buttons["Settings"], in: app)
        XCTAssertGreaterThan(portraitHeight, title.frame.height * 1.5, "The title is truncated in portrait")
    }

    // MARK: Helpers

    /// - Parameter appearance: The launch argument that stands in for the saved
    ///   appearance. "system" ignores what an earlier test saved, so the app follows
    ///   the device. `nil` lets the app read the saved choice.
    /// - Parameter textSize: A `UIContentSizeCategory` raw value, or `nil` for the
    ///   simulator's own size.
    @MainActor
    private func launch(appearance: String? = "system", textSize: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        if let appearance {
            app.launchArguments = ["-appearance", appearance]
        }
        if let textSize {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize]
        }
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
        waitForBrightness(in: app, timeout: timeout, until: matches) {
            CGPoint(x: pointsFromLeft, y: $0.height / 2)
        }
    }

    /// Like `waitForCanvas`, for the pixel at `point`, which gets the screen size.
    @MainActor
    private func waitForBrightness(
        in app: XCUIApplication, timeout: TimeInterval,
        until matches: (Double) -> Bool, at point: (CGSize) -> CGPoint
    ) -> (screenshot: XCUIScreenshot, brightness: Double) {
        let deadline = Date().addingTimeInterval(timeout)
        var screenshot = app.screenshot()
        var brightness = self.brightness(in: screenshot, at: point(screenshot.image.size))
        while !matches(brightness), Date() < deadline {
            Thread.sleep(forTimeInterval: 0.5)
            screenshot = app.screenshot()
            brightness = self.brightness(in: screenshot, at: point(screenshot.image.size))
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

    /// Largest RGB component (0–1) of the screenshot's pixel at `point`, in points.
    @MainActor
    private func brightness(in screenshot: XCUIScreenshot, at point: CGPoint) -> Double {
        let point = CGRect(origin: point, size: CGSize(width: 1, height: 1))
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

    @MainActor
    private func confirmReset(in app: XCUIApplication) {
        app.buttons["Reset meal plan"].tap()
        let alert = app.alerts["Reset meal plan?"]
        XCTAssertTrue(alert.waitForExistence(timeout: timeout))
        alert.buttons["Reset"].tap()
        XCTAssertTrue(app.staticTexts["Settings"].waitForNonExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["Create your meal plan"].wait(for: \.isHittable, toEqual: true, timeout: timeout))
    }

    @MainActor
    private func sendToBackgroundAndBack(_ app: XCUIApplication) {
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: controlTimeout)
                      || app.state == .runningBackgroundSuspended)
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: controlTimeout))
    }

    @MainActor
    private func assertIsOnScreen(_ element: XCUIElement, in app: XCUIApplication, line: UInt = #line) {
        XCTAssertTrue(app.frame.contains(element.frame), "\(element.frame) is not inside \(app.frame)", line: line)
    }

    @MainActor
    private func rotateToLandscape(_ app: XCUIApplication) {
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.wait(for: \.isLandscape, toEqual: true, timeout: timeout))
        Thread.sleep(forTimeInterval: rotationAnimation)
    }

    /// Drags the plan by most of the screen height. The drag starts wherever the
    /// finger lands, header or card, as nothing in the page may swallow it.
    @MainActor
    private func scrollPlan(in app: XCUIApplication, up: Bool) {
        let low = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        let high = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1))
        (up ? low : high).press(forDuration: 0.05, thenDragTo: up ? high : low,
                                withVelocity: .slow, thenHoldForDuration: 0.1)
        Thread.sleep(forTimeInterval: sheetAnimation)
    }

    /// The day's heading sits in the leading half: its card is the one paged to.
    @MainActor
    private func assertDayCardIsCentred(_ day: String, in app: XCUIApplication, line: UInt = #line) {
        let heading = app.staticTexts[day]
        XCTAssertTrue(heading.waitForExistence(timeout: timeout), "\(day) has no card", line: line)
        XCTAssertTrue(heading.isHittable, "\(day) is not visible: \(heading.frame)", line: line)
        XCTAssertGreaterThan(heading.frame.minX, 0, line: line)
        XCTAssertLessThan(heading.frame.minX, app.frame.width / 2, line: line)
    }

    @MainActor
    private func assertThePlanScrollsInLandscape(textSize: String, name: String) {
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launch(textSize: textSize)
        openMealPlan(in: app)
        rotateToLandscape(app)
        attach(XCUIScreen.main.screenshot(), named: "Plan landscape \(name) top")
        let gear = app.buttons["Settings"]
        let gearTop = gear.frame.minY
        XCTAssertGreaterThanOrEqual(gearTop, 0, "The gear is cut off at the top: \(gear.frame)")
        XCTAssertTrue(gear.isHittable)

        scrollPlan(in: app, up: true)
        attach(XCUIScreen.main.screenshot(), named: "Plan landscape \(name) scrolled")
        let day = app.staticTexts["Monday"]
        XCTAssertTrue(day.isHittable, "One scroll does not reach the day card: \(day.frame)")
        XCTAssertLessThan(day.frame.minY, app.frame.height / 2, "Too little of the day card shows: \(day.frame)")

        let recipe = app.staticTexts["Recipe"].firstMatch
        for _ in 1...4 where !recipe.isHittable { scrollPlan(in: app, up: true) }
        XCTAssertTrue(recipe.isHittable, "The end of the day card can't be reached: \(recipe.frame)")
        scrollPlan(in: app, up: true)
        attach(XCUIScreen.main.screenshot(), named: "Plan landscape \(name) end")

        for _ in 1...6 where gear.frame.minY < gearTop { scrollPlan(in: app, up: false) }
        XCTAssertEqual(gear.frame.minY, gearTop, accuracy: 1, "The plan does not scroll back to the gear")
        XCTAssertTrue(gear.isHittable)
    }

    @MainActor
    private func openSettings(in app: XCUIApplication) {
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.staticTexts["Settings"].waitForExistence(timeout: timeout))
        Thread.sleep(forTimeInterval: sheetAnimation)
    }

    /// Swipes the sheet down by its heading, the way a person closes it.
    @MainActor
    private func closeSettings(in app: XCUIApplication) {
        let heading = app.staticTexts["Settings"]
        let start = heading.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = start.withOffset(CGVector(dx: 0, dy: app.frame.height - heading.frame.midY - 10))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0)
        XCTAssertTrue(heading.waitForNonExistence(timeout: timeout), "The Settings sheet can't be swiped away")
    }

    /// Taps the trailing edge of the row, where the control is: the middle of the
    /// element is empty space that doesn't flip it.
    @MainActor
    private func setDarkMode(_ isOn: Bool, in app: XCUIApplication) {
        let darkMode = app.switches["Dark mode"]
        XCTAssertEqual(darkMode.value as? String, isOn ? "0" : "1")
        darkMode.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 0.5))
            .withOffset(CGVector(dx: -30, dy: 0)).tap()
        XCTAssertTrue(darkMode.wait(for: \.value.asString, toEqual: isOn ? "1" : "0", timeout: timeout))
    }

    /// The sheet canvas left of the heading: #FDFFFB in light, black in dark.
    @MainActor
    private func assertSheetCanvas(in app: XCUIApplication, isDark: Bool, line: UInt = #line) {
        let heading = app.staticTexts["Settings"].frame
        let canvas = waitForBrightness(
            in: app, timeout: controlTimeout, until: { isDark ? $0 < 0.1 : $0 > 0.9 },
            at: { _ in CGPoint(x: heading.minX - 10, y: heading.midY) }
        )
        XCTAssertTrue(isDark ? canvas.brightness < 0.1 : canvas.brightness > 0.9,
                      "Sheet canvas brightness is \(canvas.brightness)", line: line)
    }

    /// The plan background at the left edge, level with the gear. Its largest RGB
    /// component is 0.78 in light (#34C759) and 0.32 in dark (#155228), so the
    /// threshold sits in the middle.
    @MainActor
    private func assertPlanBackground(in app: XCUIApplication, isDark: Bool, line: UInt = #line) {
        let y = app.buttons["Settings"].frame.midY
        let background = waitForBrightness(
            in: app, timeout: controlTimeout, until: { ($0 < 0.55) == isDark },
            at: { _ in CGPoint(x: 6, y: y) }
        )
        XCTAssertEqual(background.brightness < 0.55, isDark,
                       "Plan background brightness is \(background.brightness)", line: line)
    }
}

private extension XCUIElement {
    var isLandscape: Bool { frame.width > frame.height }
}

private extension Optional where Wrapped == Any {
    /// An element's `value` as text, so it can be waited for.
    var asString: String? { self as? String }
}
