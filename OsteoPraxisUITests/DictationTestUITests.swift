import XCTest

final class DictationTestUITests: XCTestCase {
    private let fields = [
        "chiefComplaint",
        "sinceWhen",
        "trigger",
        "localisation",
        "painIntensity",
        "character",
        "aggravatingFactors",
        "relievingFactors"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testDictationFlowInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        let record = app.buttons["dictation.record"]
        XCTAssertTrue(record.waitForExistence(timeout: 30))
        XCTAssertEqual(record.label, "Aufnehmen")
        attach(app, name: "dictation-de")

        record.tap()
        let stop = app.buttons["dictation.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()

        let transcript = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Testperson")).firstMatch
        XCTAssertTrue(transcript.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["rating.acceptAll"].exists)
        attach(app, name: "rating-de")
        markFields(in: app)

        let finish = app.buttons["rating.finish"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        waitUntilEnabled(finish)
        finish.tap()

        let row = app.descendants(matching: .any)["trial.row"]
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["trial.export"].waitForExistence(timeout: 5))
        attach(app, name: "trials-de")
    }

    func testDictationFlowInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        let record = app.buttons["dictation.record"]
        XCTAssertTrue(record.waitForExistence(timeout: 30))
        XCTAssertEqual(record.label, "Record")
        attach(app, name: "dictation-en")

        record.tap()
        let stop = app.buttons["dictation.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()

        let transcript = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Testperson")).firstMatch
        XCTAssertTrue(transcript.waitForExistence(timeout: 10))
        attach(app, name: "rating-en")
        markFields(in: app)

        let finish = app.buttons["rating.finish"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        waitUntilEnabled(finish)
        finish.tap()

        let row = app.descendants(matching: .any)["trial.row"]
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        attach(app, name: "trials-en")
    }

    func testUnavailableModelInGerman() {
        let app = launch(language: "de", locale: "de_DE", extra: ["-uiTestUnavailable"])
        let intelligence = app.staticTexts["availability.appleIntelligence"]
        XCTAssertTrue(intelligence.waitForExistence(timeout: 30))
        XCTAssertTrue(intelligence.label.contains("Apple Intelligence"))
        XCTAssertTrue(app.staticTexts["availability.speechAsset"].exists)
        XCTAssertTrue(app.buttons["availability.download"].exists)
        XCTAssertFalse(app.buttons["dictation.record"].exists)
        attach(app, name: "unavailable-de")
    }

    func testUnavailableModelInEnglish() {
        let app = launch(language: "en", locale: "en_US", extra: ["-uiTestUnavailable"])
        let intelligence = app.staticTexts["availability.appleIntelligence"]
        XCTAssertTrue(intelligence.waitForExistence(timeout: 30))
        XCTAssertEqual(intelligence.label, "Apple Intelligence is turned off.")
        XCTAssertTrue(app.staticTexts["availability.speechAsset"].exists)
        attach(app, name: "unavailable-en")
    }

    func testStoreOpenFailureInGerman() {
        let app = launch(language: "de", locale: "de_DE", fixtures: false, extra: ["-uiTestStoreFailure"])
        let title = app.staticTexts["store.error.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(title.label, "Die lokale Datenbank konnte nicht geöffnet werden.")
        attach(app, name: "store-error-de")
    }

    func testStoreOpenFailureInEnglish() {
        let app = launch(language: "en", locale: "en_US", fixtures: false, extra: ["-uiTestStoreFailure"])
        let title = app.staticTexts["store.error.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(title.label, "The local database could not be opened.")
        attach(app, name: "store-error-en")
    }

    private func markFields(in app: XCUIApplication) {
        for field in fields {
            let mark = field == "painIntensity" ? "wrong" : "right"
            let button = app.buttons["rating.\(field).\(mark)"]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            if !button.isHittable {
                app.scrollViews["rating.fields.scroll"].swipeUp()
            }
            button.tap()
        }
        let correction = app.textFields["rating.painIntensity.correction"]
        XCTAssertTrue(correction.waitForExistence(timeout: 5))
        correction.tap()
        correction.typeText("5")
    }

    private func waitUntilEnabled(_ element: XCUIElement) {
        let enabled = NSPredicate(format: "isEnabled == true")
        let expectation = XCTNSPredicateExpectation(predicate: enabled, object: element)
        wait(for: [expectation], timeout: 5)
    }

    private func launch(
        language: String,
        locale: String,
        fixtures: Bool = true,
        extra: [String] = []
    ) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-AppleLanguages",
            "(\(language))",
            "-AppleLocale",
            locale
        ]
        if fixtures {
            arguments.append("-uiTestFixtures")
        }
        arguments.append(contentsOf: extra)
        app.launchArguments = arguments
        app.launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        return app
    }

    private func attach(_ app: XCUIApplication, name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
