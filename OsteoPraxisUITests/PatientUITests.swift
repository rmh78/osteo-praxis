import XCTest

@MainActor
final class PatientUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testEmptyPatientListInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        let empty = app.staticTexts["patient.empty"]
        XCTAssertTrue(empty.waitForExistence(timeout: 30))
        XCTAssertEqual(empty.label, "Noch keine Patienten. Lege den ersten an.")
        XCTAssertTrue(app.buttons["patient.add"].exists)
        attach(app, name: "patients-empty-de")
    }

    func testFilledPatientListAndDetailInGerman() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        XCTAssertTrue(app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch.exists)
        attach(app, name: "patients-filled-de")

        row.tap()
        let detail = app.descendants(matching: .any)["patient.detail"].firstMatch
        XCTAssertTrue(detail.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.row.first"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.row.followUp"].firstMatch.exists)
        attach(app, name: "patient-detail-de")
    }

    func testSearchAndEditPatient() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        let search = app.textFields["patient.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 30))
        search.tap()
        search.typeText("Mül")
        XCTAssertTrue(app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch.exists)

        app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch.tap()
        let edit = app.buttons["patient.edit"]
        XCTAssertTrue(edit.waitForExistence(timeout: 5))
        edit.tap()
        let name = app.textFields["patient.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText(" senior")
        app.buttons["patient.save"].tap()
        XCTAssertTrue(app.staticTexts["Theo Müller senior"].waitForExistence(timeout: 5))
    }

    func testCreatePatientAndAppointmentNow() {
        let app = launch(language: "de", locale: "de_DE")
        let add = app.buttons["patient.add"]
        XCTAssertTrue(add.waitForExistence(timeout: 30))
        add.tap()
        let name = app.textFields["patient.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("Nora Beispiel")
        app.buttons["patient.save"].tap()
        let detail = app.descendants(matching: .any)["patient.detail"].firstMatch
        XCTAssertTrue(detail.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["patient.detail.name"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(app.descendants(matching: .any)["patient.detail.name"].firstMatch.label.contains("Nora Beispiel"), true)
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.kind.first"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.anamnesis"].firstMatch.exists)
    }

    func testSaveAndStartFirstAppointment() {
        let app = launch(language: "de", locale: "de_DE")
        let add = app.buttons["patient.add"]
        XCTAssertTrue(add.waitForExistence(timeout: 30))
        add.tap()
        let name = app.textFields["patient.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["patient.saveAndStartFirst"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["patient.saveAndStartFirst"].label, "Speichern & Ersttermin starten")
        name.tap()
        name.typeText("Nora Beispiel")
        app.buttons["patient.saveAndStartFirst"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.kind.first"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.anamnesis"].firstMatch.exists)
        XCTAssertTrue(app.buttons["appointment.step.anamnesis"].exists)
    }

    func testPhasesFollowUpAndHypothesisGateInGerman() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openFollowUp(in: app)
        let prior = app.descendants(matching: .any)["appointment.prior"].firstMatch
        reveal(prior, in: app)
        XCTAssertTrue(prior.waitForExistence(timeout: 5))
        let update = app.descendants(matching: .any)["appointment.updateSinceLast"].firstMatch
        reveal(update, in: app)
        XCTAssertTrue(update.exists)
        let complaint = app.descendants(matching: .any)["appointment.prior.field.chiefComplaint"].firstMatch
        reveal(complaint, in: app)
        XCTAssertEqual(complaint.label, "Stechende Nackenschmerzen links")
        attach(app, name: "appointment-followup-de")

        app.buttons["appointment.step.visual"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch.waitForExistence(timeout: 5))
        attach(app, name: "appointment-visual-de")

        app.buttons["appointment.step.examination"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.hypothesis"].firstMatch.waitForExistence(timeout: 5))
        attach(app, name: "appointment-examination-de")

        app.buttons["appointment.step.therapy"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.step.therapy.locked"].firstMatch.exists)
        XCTAssertFalse(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.exists)
        attach(app, name: "appointment-therapy-de")

        app.buttons["appointment.step.anamnesis"].tap()
        let pain = app.textFields["appointment.field.painIntensity"]
        reveal(pain, in: app)
        pain.tap()
        pain.typeText("12")
        let correction = app.staticTexts["appointment.painNeedsCorrection"]
        XCTAssertTrue(correction.waitForExistence(timeout: 5))
        if app.keyboards.element.exists {
            pain.typeText("\n")
        }
        attach(app, name: "appointment-pain-de")

        app.buttons["appointment.complete"].tap()
        XCTAssertTrue(app.staticTexts["appointment.hypothesisMissing"].waitForExistence(timeout: 5))
        XCTAssertEqual(
            app.staticTexts["appointment.hypothesisMissing"].label,
            "Arbeitshypothese fehlt"
        )
        attach(app, name: "appointment-hypothesis-de")
    }

    func testFilledPatientListInEnglish() {
        let app = launch(language: "en", locale: "en_US", seed: true)
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        XCTAssertTrue(app.descendants(matching: .any)["patient.list"].firstMatch.exists)
        attach(app, name: "patients-filled-en")
        row.tap()
        openFollowUp(in: app)
        let kind = app.descendants(matching: .any)["appointment.kind.followUp"].firstMatch
        XCTAssertTrue(kind.waitForExistence(timeout: 5))
        XCTAssertEqual(kind.label, "Follow-up")
        attach(app, name: "appointment-followup-en")
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.78))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.28))
        for _ in 0..<8 {
            if element.exists, element.isHittable { return }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
        XCTAssertTrue(element.waitForExistence(timeout: 2))
    }

    private func openFollowUp(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        if !app.buttons["appointment.row.followUp"].exists {
            XCTAssertTrue(row.waitForExistence(timeout: 30))
            row.tap()
        }
        let followUp = app.descendants(matching: .any)["appointment.row.followUp"].firstMatch
        XCTAssertTrue(followUp.waitForExistence(timeout: 5))
        followUp.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
    }

    private func launch(language: String, locale: String, seed: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-AppleLanguages", "(\(language))",
            "-AppleLocale", locale,
            "-uiTestDistribution", "hidden",
            "-uiTestFixtures",
            "-uiTestUnlocked"
        ]
        if seed {
            arguments.append(contentsOf: ["-uiTestPatientSeed"])
        }
        app.launchArguments = arguments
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
