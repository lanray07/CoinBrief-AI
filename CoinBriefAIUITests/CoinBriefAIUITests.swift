import XCTest

final class CoinBriefAIUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunchShowsCoinBriefExperience() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(
            app.staticTexts["CoinBrief AI"].waitForExistence(timeout: 3) ||
            app.navigationBars["Briefing"].waitForExistence(timeout: 3)
        )
    }

    @MainActor
    func testStoreScreens() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-hasCompletedOnboarding", "YES"]
        app.launch()
        func capture(_ name: String) {
            let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            attachment.name = name
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        XCTAssertTrue(app.navigationBars["Briefing"].waitForExistence(timeout: 15))
        let loaded = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'min read'")).firstMatch
        if loaded.waitForExistence(timeout: 40) { capture("Briefing") }
        let sources = app.buttons["Sources"].firstMatch
        XCTAssertTrue(sources.waitForExistence(timeout: 10))
        sources.tap()
        XCTAssertTrue(app.staticTexts["Evidence sources"].waitForExistence(timeout: 10))
        capture("Sources")
    }
}

