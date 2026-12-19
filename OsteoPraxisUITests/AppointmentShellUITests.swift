import XCTest

@MainActor
final class AppointmentShellUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppointmentShellInGerman() {
        captureShell(language: "de", locale: "de_DE", suffix: "de")
    }

    func testAppointmentShellInEnglish() {
        captureShell(language: "en", locale: "en_US", suffix: "en")
    }

    private func captureShell(language: String, locale: String, suffix: String) {
        let app = launch(language: language, locale: locale)
        openFollowUp(in: app)

        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(app.buttons["appointment.step.anamnesis"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["appointment.complete"].exists)
        attach(app, name: "appointment-shell-portrait-\(suffix)")

        openOverflow(in: app)
        attach(app, name: "appointment-overflow-portrait-\(suffix)")
        dismissPopover(in: app)

        openDateEditor(in: app)
        attach(app, name: "appointment-date-popover-portrait-\(suffix)")
        dismissPopover(in: app)

        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.buttons["appointment.step.anamnesis"].waitForExistence(timeout: 5))
        attach(app, name: "appointment-shell-landscape-\(suffix)")

        openDateEditor(in: app)
        attach(app, name: "appointment-date-popover-landscape-\(suffix)")
        dismissPopover(in: app)

        openOverflow(in: app)
        attach(app, name: "appointment-overflow-landscape-\(suffix)")
        XCUIDevice.shared.orientation = .portrait
    }

    private func openDateEditor(in app: XCUIApplication) {
        let meta = app.descendants(matching: .any)["appointment.meta"].firstMatch
        XCTAssertTrue(meta.waitForExistence(timeout: 5))
        meta.tap()
        let editor = app.descendants(matching: .any)["appointment.date.editor"].firstMatch
        if editor.waitForExistence(timeout: 3) { return }
        meta.tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
    }

    private func openOverflow(in app: XCUIApplication) {
        let more = app.buttons["appointment.more"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 5))
        more.tap()
        let delete = app.descendants(matching: .any)["appointment.delete"].firstMatch
        if delete.waitForExistence(timeout: 3) { return }
        XCTAssertTrue(
            app.buttons["Delete"].waitForExistence(timeout: 2)
                || app.buttons["Löschen"].waitForExistence(timeout: 2)
        )
    }

    private func dismissPopover(in app: XCUIApplication) {
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75)).tap()
        _ = app.descendants(matching: .any)["appointment.date.editor"].firstMatch.waitForNonExistence(timeout: 3)
    }

    private func openFollowUp(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let followUp = app.descendants(matching: .any)["appointment.row.followUp"].firstMatch
        XCTAssertTrue(followUp.waitForExistence(timeout: 5))
        followUp.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
    }

    private func launch(language: String, locale: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(\(language))",
            "-AppleLocale", locale,
            "-uiTestDistribution", "hidden",
            "-uiTestFixtures",
            "-uiTestUnlocked",
            "-uiTestPatientSeed",
            "-uiTestReduceMotion"
        ]
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        return app
    }

    private func attach(_ app: XCUIApplication, name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
