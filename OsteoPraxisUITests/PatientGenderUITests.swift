import XCTest

@MainActor
final class PatientGenderUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testPatientEditorSavesEachGenderInGerman() {
        assertEditorSavesGenders(
            language: "de",
            locale: "de_DE",
            labels: [
                "female": "Frau",
                "male": "Mann",
                "notSpecified": "Keine Angabe"
            ]
        )
    }

    func testPatientEditorSavesEachGenderInEnglish() {
        assertEditorSavesGenders(
            language: "en",
            locale: "en_US",
            labels: [
                "female": "Female",
                "male": "Male",
                "notSpecified": "Not specified"
            ]
        )
    }

    func testStep2UsesAdaFemaleSketchWithoutSwitcher() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openAdaInspection(in: app)
        assertSketch("female", in: app)
        assertNoFigureSwitcher(in: app)
    }

    func testStep2UsesTheoMaleSketchWithoutSwitcher() {
        let app = launch(language: "en", locale: "en_US", seed: true)
        openTheoInspection(in: app)
        assertSketch("male", in: app)
        assertNoFigureSwitcher(in: app)
    }

    func testStep2UsesFemaleSketchWhenGenderIsNotSpecified() {
        let app = launch(language: "de", locale: "de_DE", seed: false)
        createPatient("Nora Beispiel", gender: "notSpecified", startAppointment: true, in: app)
        app.buttons["appointment.step.visual"].tap()
        assertSketch("female", in: app)
        assertNoFigureSwitcher(in: app)
    }

    private func assertEditorSavesGenders(
        language: String,
        locale: String,
        labels: [String: String]
    ) {
        let app = launch(language: language, locale: locale, seed: false)
        XCTAssertTrue(app.buttons["patient.add"].waitForExistence(timeout: 30))
        app.buttons["patient.add"].tap()
        XCTAssertTrue(app.textFields["patient.name"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["patient.gender.female"].label, labels["female"])
        XCTAssertEqual(app.buttons["patient.gender.male"].label, labels["male"])
        XCTAssertEqual(app.buttons["patient.gender.notSpecified"].label, labels["notSpecified"])
        XCTAssertTrue(app.buttons["patient.gender.notSpecified"].isSelected)

        app.buttons["patient.gender.female"].tap()
        XCTAssertTrue(app.buttons["patient.gender.female"].isSelected)
        typeName("Nora Beispiel", in: app)
        app.buttons["patient.save"].tap()

        reopenEditor(in: app)
        XCTAssertTrue(app.buttons["patient.gender.female"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["patient.gender.female"].isSelected)
        app.buttons["patient.gender.male"].tap()
        app.buttons["patient.save"].tap()

        reopenEditor(in: app)
        XCTAssertTrue(app.buttons["patient.gender.male"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["patient.gender.male"].isSelected)
        app.buttons["patient.gender.notSpecified"].tap()
        app.buttons["patient.save"].tap()

        reopenEditor(in: app)
        XCTAssertTrue(app.buttons["patient.gender.notSpecified"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["patient.gender.notSpecified"].isSelected)
        app.buttons["patient.cancel"].tap()
    }

    private func createPatient(
        _ name: String,
        gender: String,
        startAppointment: Bool,
        in app: XCUIApplication
    ) {
        XCTAssertTrue(app.buttons["patient.add"].waitForExistence(timeout: 30))
        app.buttons["patient.add"].tap()
        XCTAssertTrue(app.textFields["patient.name"].waitForExistence(timeout: 5))
        typeName(name, in: app)
        app.buttons["patient.gender.\(gender)"].tap()
        if startAppointment {
            app.buttons["patient.saveAndStartFirst"].tap()
            XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        } else {
            app.buttons["patient.save"].tap()
        }
    }

    private func typeName(_ name: String, in app: XCUIApplication) {
        let field = app.textFields["patient.name"]
        field.tap()
        field.typeText(name)
    }

    private func reopenEditor(in app: XCUIApplication) {
        let edit = app.buttons["patient.edit"]
        XCTAssertTrue(edit.waitForExistence(timeout: 5))
        edit.tap()
        XCTAssertTrue(app.descendants(matching: .any)["patient.editor"].firstMatch.waitForExistence(timeout: 5))
    }

    private func openAdaInspection(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let followUp = app.descendants(matching: .any)["appointment.row.followUp"].firstMatch
        XCTAssertTrue(followUp.waitForExistence(timeout: 5))
        followUp.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.visual"].tap()
    }

    private func openTheoInspection(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.visual"].tap()
    }

    private func assertSketch(_ figure: String, in app: XCUIApplication) {
        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.bodyFigure.\(figure)"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(sketch.value as? String, "0")
    }

    private func assertNoFigureSwitcher(in app: XCUIApplication) {
        XCTAssertFalse(app.buttons["appointment.inspection.figure.female"].exists)
        XCTAssertFalse(app.buttons["appointment.inspection.figure.male"].exists)
        XCTAssertFalse(app.buttons["Frau"].exists)
        XCTAssertFalse(app.buttons["Mann"].exists)
    }

    private func launch(language: String, locale: String, seed: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-AppleLanguages", "(\(language))",
            "-AppleLocale", locale,
            "-uiTestDistribution", "hidden",
            "-uiTestFixtures",
            "-uiTestUnlocked",
            "-uiTestReduceMotion"
        ]
        if seed {
            arguments.append("-uiTestPatientSeed")
        }
        app.launchArguments = arguments
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        return app
    }
}
