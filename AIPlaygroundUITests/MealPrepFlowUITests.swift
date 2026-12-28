//
//  MealPrepFlowUITests.swift
//  AIPlaygroundUITests
//
//  Walks the five MealPrep screens the way a person would.
//

import XCTest

final class MealPrepFlowUITests: XCTestCase {
    private let timeout: TimeInterval = 3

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

    // MARK: Helpers

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        return app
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
