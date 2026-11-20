import XCTest

@MainActor
final class AppointmentDictationUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppointmentDictationInGerman() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openFirstVisit(in: app)
        assertFieldLabels(Self.germanFieldLabels, in: app)

        recordAndStop(in: app, captureRecording: true)
        let dictated = app.descendants(matching: .any)["appointment.dictated.sinceWhen"].firstMatch
        reveal(dictated, in: app)
        XCTAssertTrue(dictated.waitForExistence(timeout: 10))
        XCTAssertEqual(dictated.label, "Diktiert")
        XCTAssertTrue(app.buttons["appointment.confirm.sinceWhen"].exists)
        XCTAssertFalse(app.staticTexts["appointment.proposal.chiefComplaint"].exists)
        attach(app, name: "c04-dictated-de")

        let sinceWhen = field("appointment.field.sinceWhen", in: app)
        reveal(sinceWhen, in: app)
        type(" korrigiert", into: sinceWhen, in: app)
        XCTAssertFalse(app.descendants(matching: .any)["appointment.dictated.sinceWhen"].firstMatch.exists)
        app.buttons["appointment.step.examination"].tap()
        let hypothesis = field("appointment.hypothesis", in: app)
        reveal(hypothesis, in: app)
        type("Eigene These", into: hypothesis, in: app)
        app.buttons["appointment.complete"].tap()
        XCTAssertFalse(app.staticTexts["appointment.hypothesisMissing"].waitForExistence(timeout: 2))

        leaveAppointment(in: app)
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))

        let complaint = field("appointment.field.chiefComplaint", in: app)
        reveal(complaint, in: app)
        type("Tippeingabe", into: complaint, in: app)
        app.staticTexts["appointment.label.chiefComplaint"].tap()
        let typed = complaint.value as? String ?? ""
        XCTAssertTrue(typed.contains("Tippeingabe"), "chief complaint should keep the typed text, got \(typed)")

        recordAndStop(in: app, captureRecording: false)
        let offer = app.descendants(matching: .any)["appointment.offer.chiefComplaint"].firstMatch
        reveal(offer, in: app)
        XCTAssertTrue(offer.waitForExistence(timeout: 10))
        let entry = app.staticTexts["appointment.entry.chiefComplaint"]
        let proposal = app.staticTexts["appointment.proposal.chiefComplaint"]
        reveal(entry, in: app)
        XCTAssertEqual(entry.label, "Deine Eingabe")
        XCTAssertEqual(proposal.label, "Vorschlag aus Diktat")
        XCTAssertTrue(app.buttons["appointment.offer.accept.chiefComplaint"].exists)
        attach(app, name: "c04-offer-de")
    }

    func testModelUnavailableInGerman() {
        let app = launch(language: "de", locale: "de_DE", seed: true, extra: ["-uiTestModelUnavailable"])
        openFirstVisit(in: app)
        let unavailable = app.staticTexts["appointment.modelUnavailable"]
        reveal(unavailable, in: app)
        XCTAssertTrue(unavailable.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["availability.appleIntelligence"].exists)

        let record = app.buttons["appointment.dictate"]
        reveal(record, in: app)
        XCTAssertTrue(record.waitForExistence(timeout: 5))
        record.tap()
        let stop = app.buttons["appointment.dictate.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()

        let transcript = app.descendants(matching: .any)["appointment.transcript"].firstMatch
        reveal(transcript, in: app)
        XCTAssertTrue(transcript.waitForExistence(timeout: 10))
        XCTAssertFalse(app.descendants(matching: .any)["appointment.dictated.sinceWhen"].firstMatch.exists)
        attach(app, name: "c04-unavailable-de")
    }

    func testArchiveSwipeInGerman() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        let archive = revealArchive(on: row, in: app)
        XCTAssertTrue(archive.exists)
        attach(app, name: "c04-archive-de")
    }

    func testDeleteConfirmationInGerman() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        let row = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let delete = app.buttons["patient.delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        delete.tap()
        let action = app.buttons["patient.delete.confirm.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        let dialog = app.descendants(matching: .any)["patient.delete.confirm"].firstMatch
        let alert = app.alerts.firstMatch
        let label = dialog.exists ? dialog.label : alert.label
        XCTAssertTrue(label.contains("2"), "delete confirmation should contain appointment count 2, got \(label)")
        attach(app, name: "c04-delete-de")
    }

    func testDictatedFieldsInEnglish() {
        let app = launch(language: "en", locale: "en_US", seed: true)
        openFirstVisit(in: app)
        assertFieldLabels(Self.englishFieldLabels, in: app)
        let record = app.buttons["appointment.dictate"]
        reveal(record, in: app)
        XCTAssertTrue(record.waitForExistence(timeout: 5))
        record.tap()
        let stop = app.buttons["appointment.dictate.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()
        let dictated = app.descendants(matching: .any)["appointment.dictated.chiefComplaint"].firstMatch
        reveal(dictated, in: app)
        XCTAssertTrue(dictated.waitForExistence(timeout: 10))
        XCTAssertEqual(dictated.label, "Dictated")
        attach(app, name: "c04-dictated-en")
    }

    private static let germanFieldLabels = [
        ("chiefComplaint", "Hauptbeschwerde"),
        ("sinceWhen", "Seit wann"),
        ("trigger", "Auslöser"),
        ("localisation", "Lokalisation"),
        ("painIntensity", "Schmerzintensität (0-10)"),
        ("character", "Charakter"),
        ("aggravatingFactors", "Verschlimmernd"),
        ("relievingFactors", "Lindernd")
    ]

    private static let englishFieldLabels = [
        ("chiefComplaint", "Chief complaint"),
        ("sinceWhen", "Since when"),
        ("trigger", "Trigger"),
        ("localisation", "Localisation"),
        ("painIntensity", "Pain intensity (0-10)"),
        ("character", "Character"),
        ("aggravatingFactors", "Aggravating"),
        ("relievingFactors", "Relieving")
    ]

    private func assertFieldLabels(_ pairs: [(String, String)], in app: XCUIApplication) {
        for (name, label) in pairs {
            let caption = app.staticTexts["appointment.label.\(name)"]
            reveal(caption, in: app)
            XCTAssertTrue(caption.exists, name)
            XCTAssertEqual(caption.label, label)
            let input = field("appointment.field.\(name)", in: app)
            XCTAssertEqual(input.label, label, name)
        }
    }

    private func recordAndStop(in app: XCUIApplication, captureRecording: Bool) {
        let record = app.buttons["appointment.dictate"]
        reveal(record, in: app)
        XCTAssertTrue(record.waitForExistence(timeout: 5))
        record.tap()
        let recording = app.descendants(matching: .any)["appointment.dictation.recording"].firstMatch
        XCTAssertTrue(recording.waitForExistence(timeout: 5))
        if captureRecording {
            attach(app, name: "c04-recording-de")
        }
        let stop = app.buttons["appointment.dictate.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()
    }

    private func leaveAppointment(in app: XCUIApplication) {
        let named = app.navigationBars.buttons["Theo Müller"]
        if named.waitForExistence(timeout: 2) {
            named.tap()
        } else {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
        XCTAssertTrue(app.buttons["appointment.now"].waitForExistence(timeout: 5))
    }

    private func openFirstVisit(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.kind.first"].firstMatch.exists)
    }

    private func revealArchive(on row: XCUIElement, in app: XCUIApplication) -> XCUIElement {
        let button = app.buttons["patient.archive"]
        let start = row.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
        let end = row.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.5))
        for _ in 0..<4 {
            start.press(forDuration: 0.05, thenDragTo: end)
            if button.waitForExistence(timeout: 2) {
                return button
            }
        }
        XCTAssertTrue(button.waitForExistence(timeout: 2))
        return button
    }

    private func field(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let textField = app.textFields[identifier]
        if textField.exists { return textField }
        let textView = app.textViews[identifier]
        if textView.exists { return textView }
        return app.descendants(matching: .any)[identifier].firstMatch
    }

    private func type(_ text: String, into element: XCUIElement, in app: XCUIApplication) {
        element.tap()
        if app.keyboards.element.waitForExistence(timeout: 2) {
            app.typeText(text)
            let ret = app.keyboards.buttons["Return"]
            if ret.isHittable {
                ret.tap()
            }
        } else {
            element.typeText(text)
        }
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        let top = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.28))
        let bottom = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.78))
        for _ in 0..<6 {
            if element.exists, element.isHittable { return }
            top.press(forDuration: 0.02, thenDragTo: bottom)
        }
        for _ in 0..<10 {
            if element.exists, element.isHittable { return }
            bottom.press(forDuration: 0.02, thenDragTo: top)
        }
        XCTAssertTrue(element.waitForExistence(timeout: 2))
    }

    private func launch(
        language: String,
        locale: String,
        seed: Bool = false,
        extra: [String] = []
    ) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-AppleLanguages", "(\(language))",
            "-AppleLocale", locale,
            "-uiTestDistribution", "hidden",
            "-uiTestFixtures",
            "-uiTestUnlocked"
        ]
        if seed {
            arguments.append("-uiTestPatientSeed")
        }
        arguments.append(contentsOf: extra)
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
