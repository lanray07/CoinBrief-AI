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
    func testLocalizedScreens() throws {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "Translations", withExtension: "json"))
        let catalog = try JSONDecoder().decode([String: [String: String]].self, from: Data(contentsOf: url))
        let app = XCUIApplication()
        for code in catalog.keys.sorted() {
            let strings = try XCTUnwrap(catalog[code])
            app.launchArguments = ["-hasCompletedOnboarding", "YES", "-interfaceLanguage", code,
                                   "-AppleLanguages", "(\(code))", "-AppleLocale", code]
            app.launch()
            let tab = app.buttons[try XCTUnwrap(strings["Sources"])].firstMatch
            XCTAssertTrue(tab.waitForExistence(timeout: 25), code)
            tab.tap()
            let heading = app.staticTexts[try XCTUnwrap(strings["Evidence sources"])]
            XCTAssertTrue(heading.waitForExistence(timeout: 15), code)
            XCTAssertTrue(app.staticTexts["Ethereum Foundation"].firstMatch.waitForExistence(timeout: 10), code)
            XCTAssertTrue(app.frame.contains(heading.frame), code)
            func capture(_ screen: String) {
                let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
                attachment.name = code + "-" + screen
                attachment.lifetime = .keepAlways
                add(attachment)
            }
            capture("Sources")
            let profile = app.buttons[try XCTUnwrap(strings["Profile"])].firstMatch
            XCTAssertTrue(profile.waitForExistence(timeout: 10), code)
            profile.tap()
            let voice = app.staticTexts[try XCTUnwrap(strings["Reading voice"])].firstMatch
            XCTAssertTrue(voice.waitForExistence(timeout: 10), code)
            XCTAssertTrue(app.frame.contains(voice.frame), code)
            capture("Profile")
            let trust = app.buttons["trustCentreLink"].firstMatch
            XCTAssertTrue(trust.waitForExistence(timeout: 10), code)
            if !trust.isHittable { app.swipeUp() }
            trust.tap()
            let title = app.staticTexts[try XCTUnwrap(strings["Trust Centre"])].firstMatch
            XCTAssertTrue(title.waitForExistence(timeout: 10), code)
            XCTAssertTrue(app.frame.contains(title.frame), code)
            capture("Trust")
            app.terminate()
        }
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
        let loaded = app.staticTexts["briefDuration"]
        if loaded.waitForExistence(timeout: 40) { capture("Briefing") }
        let sources = app.buttons["Sources"].firstMatch
        XCTAssertTrue(sources.waitForExistence(timeout: 10))
        sources.tap()
        XCTAssertTrue(app.staticTexts["Evidence sources"].waitForExistence(timeout: 10))
        capture("Sources")
    }
}

