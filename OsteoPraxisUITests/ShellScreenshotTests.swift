import XCTest

final class ShellScreenshotTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testShellInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        assertShell(app, emptyLabel: "Noch keine Patienten")
        attach(app, name: "shell-de")
    }

    func testShellInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        assertShell(app, emptyLabel: "No patients yet")
        attach(app, name: "shell-en")
    }

    private func launch(language: String, locale: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-uiTestFixtures",
            "-AppleLanguages",
            "(\(language))",
            "-AppleLocale",
            locale
        ]
        app.launch()
        return app
    }

    private func assertShell(_ app: XCUIApplication, emptyLabel: String) {
        let title = app.staticTexts["Osteo Praxis"]
        XCTAssertTrue(title.waitForExistence(timeout: 20))
        let empty = app.staticTexts["patients.empty"]
        XCTAssertTrue(empty.waitForExistence(timeout: 5))
        XCTAssertEqual(empty.label, emptyLabel)
    }

    private func attach(_ app: XCUIApplication, name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
