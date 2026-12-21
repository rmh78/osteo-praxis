import UIKit
import XCTest

@MainActor
final class SafetyChecklistUITests: XCTestCase {
    private let defaultKeys = [
        "nightPain",
        "progressivePain",
        "constantPain",
        "immediateLoadPain",
        "unexplainedWeightLoss",
        "tumourHistory",
        "systemicDisease",
        "suspectedFracture",
        "osteoporosis",
        "cortisoneUse",
        "painkillerUse",
        "paresthesia"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testGermanFirstVisitLocksThenUnlocks() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openTheoNow(in: app)
        app.buttons["appointment.step.therapy"].tap()

        let marker = app.descendants(matching: .any)["safety.appAddition"].firstMatch
        XCTAssertTrue(marker.waitForExistence(timeout: 5))
        XCTAssertEqual(marker.label, "App-Zusatz")
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.step.therapy.locked"].firstMatch.exists)
        XCTAssertFalse(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.exists)
        attach(app, name: "safety-locked-de")

        answer("nightPain", "yes", in: app)
        let hint = app.descendants(matching: .any)["safety.hint"].firstMatch
        reveal(hint, in: app, upward: true)
        XCTAssertTrue(hint.waitForExistence(timeout: 5))
        XCTAssertEqual(hint.label, "Ärztliche Abklärung empfohlen")
        XCTAssertTrue(app.descendants(matching: .any)["safety.decision"].firstMatch.exists)
        XCTAssertFalse(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.exists)
        attach(app, name: "safety-yes-de")

        let treat = app.descendants(matching: .any)["safety.decision.treat"].firstMatch
        reveal(treat, in: app, upward: true)
        treat.tap()
        let rationale = field("safety.rationale", in: app)
        reveal(rationale, in: app, upward: true)
        type("Testbegründung", into: rationale, in: app)

        for key in defaultKeys where key != "nightPain" {
            if key == "painkillerUse" {
                let explanation = app.descendants(matching: .any)["safety.explanation.painkillerUse"].firstMatch
                reveal(explanation, in: app)
                XCTAssertEqual(explanation.label, "verfälscht die Schmerzangabe")
            }
            answer(key, "no", in: app)
        }

        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["appointment.step.therapy.locked"].firstMatch.exists)
        attach(app, name: "safety-unlocked-de")
    }

    func testEnglishYesShowsTheSameHint() {
        let app = launch(language: "en", locale: "en_US", seed: true)
        openTheoNow(in: app)

        app.buttons["appointment.step.therapy"].tap()
        let marker = app.descendants(matching: .any)["safety.appAddition"].firstMatch
        XCTAssertTrue(marker.waitForExistence(timeout: 5))
        XCTAssertEqual(marker.label, "App addition")
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.step.therapy.locked"].firstMatch.exists)
        XCTAssertFalse(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.exists)
        attach(app, name: "safety-locked-en")

        answer("nightPain", "yes", in: app)
        let hint = app.descendants(matching: .any)["safety.hint"].firstMatch
        reveal(hint, in: app, upward: true)
        XCTAssertTrue(hint.waitForExistence(timeout: 5))
        XCTAssertEqual(hint.label, "Medical clarification recommended")
        XCTAssertTrue(app.descendants(matching: .any)["safety.decision"].firstMatch.exists)
        XCTAssertFalse(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.exists)
        attach(app, name: "safety-yes-en")

        let treat = app.descendants(matching: .any)["safety.decision.treat"].firstMatch
        reveal(treat, in: app, upward: true)
        treat.tap()
        let rationale = field("safety.rationale", in: app)
        reveal(rationale, in: app, upward: true)
        type("Test rationale", into: rationale, in: app)

        for key in defaultKeys where key != "nightPain" {
            if key == "painkillerUse" {
                let explanation = app.descendants(matching: .any)["safety.explanation.painkillerUse"].firstMatch
                reveal(explanation, in: app)
                XCTAssertEqual(explanation.label, "may mask pain reports")
            }
            answer(key, "no", in: app)
        }

        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["appointment.step.therapy.locked"].firstMatch.exists)
        attach(app, name: "safety-unlocked-en")
    }

    func testFollowUpConfirmUnchangedUnlocksStep4() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openFollowUp(in: app)
        app.buttons["appointment.step.therapy"].tap()

        let prior = app.descendants(matching: .any)["safety.prior"].firstMatch
        reveal(prior, in: app)
        XCTAssertTrue(prior.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["safety.prior.nightPain"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["safety.prior.date"].firstMatch.exists)

        let confirm = app.buttons["safety.confirmUnchanged"]
        reveal(confirm, in: app)
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        XCTAssertFalse(confirm.isSelected)
        confirm.tap()

        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["safety.confirmed"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["appointment.step.therapy.locked"].firstMatch.exists)
        attach(app, name: "safety-confirm-de")
    }

    func testSettingsCustomItemAppearsOnANewAppointment() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openSettings(in: app)
        XCTAssertTrue(app.descendants(matching: .any)["settings.screen"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["safety.catalog"].firstMatch.exists)

        app.buttons["safety.catalog.add"].tap()
        let textDE = field("safety.catalog.textDE", in: app)
        XCTAssertTrue(textDE.waitForExistence(timeout: 5))
        type("Eigenes Warnzeichen", into: textDE, in: app, dismiss: false)
        let textEN = field("safety.catalog.textEN", in: app)
        XCTAssertTrue(textEN.waitForExistence(timeout: 5))
        type("Custom warning sign", into: textEN, in: app, dismiss: false)
        attach(app, name: "safety-settings-de")
        app.buttons["safety.catalog.save"].tap()

        openTheoNow(in: app)
        app.buttons["appointment.step.therapy"].tap()
        let custom = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "safety.item.custom")
        ).firstMatch
        reveal(custom, in: app)
        XCTAssertTrue(custom.waitForExistence(timeout: 5))
        attach(app, name: "safety-settings-de")
    }

    private func openSettings(in app: XCUIApplication) {
        let more = app.descendants(matching: .any)["patient.more"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 30))
        more.tap()
        let settings = app.descendants(matching: .any)["settings.open"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
    }

    private func answer(_ key: String, _ state: String, in app: XCUIApplication) {
        let button = app.descendants(matching: .any)["safety.answer.\(key).\(state)"].firstMatch
        for _ in 0..<10 {
            if button.exists { break }
            app.swipeUp()
        }
        XCTAssertTrue(button.waitForExistence(timeout: 5), "missing safety.answer.\(key).\(state)")
        button.tap()
    }

    private func openTheoNow(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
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

    private func field(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let textField = app.textFields[identifier]
        if textField.exists { return textField }
        let textView = app.textViews[identifier]
        if textView.exists { return textView }
        return app.descendants(matching: .any)[identifier].firstMatch
    }

    private func type(
        _ text: String,
        into element: XCUIElement,
        in app: XCUIApplication,
        dismiss: Bool = true
    ) {
        XCTAssertTrue(element.waitForExistence(timeout: 5))
        if !element.isHittable {
            app.swipeUp()
        }
        element.tap()
        element.typeText(text)
        if dismiss {
            dismissKeyboard(in: app)
        }
        let value = element.value as? String ?? ""
        XCTAssertTrue(value.contains(text), "value \(value)")
    }

    private func dismissKeyboard(in app: XCUIApplication) {
        guard app.keyboards.element.exists else { return }
        let hide = app.keyboards.buttons["Tastatur ausblenden"]
        let hideEnglish = app.keyboards.buttons["Hide keyboard"]
        if hide.exists, hide.isHittable {
            hide.tap()
        } else if hideEnglish.exists, hideEnglish.isHittable {
            hideEnglish.tap()
        }
        _ = app.keyboards.element.waitForNonExistence(timeout: 2)
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication, upward: Bool = false) {
        let window = app.windows.firstMatch
        let startY: CGFloat = upward ? 0.28 : 0.78
        let endY: CGFloat = upward ? 0.78 : 0.28
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: startY))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: endY))
        for _ in 0..<12 {
            if element.exists, element.isHittable { return }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
        XCTAssertTrue(element.waitForExistence(timeout: 2))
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
            arguments.append("-uiTestPatientSeed")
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
