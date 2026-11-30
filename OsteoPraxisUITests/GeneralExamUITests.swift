import UIKit
import XCTest

@MainActor
final class GeneralExamUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testSystemGridTestRowAndChipInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        openFreshExam(in: app)
        assertBlankExam(in: app, leading: "Keine Auswahl", status: "Leer", openName: "Kraniosakral")

        app.buttons["exam.system.craniosacral.state.finding"].tap()
        type("Inhibition", into: field("exam.system.craniosacral.quickTest", in: app), in: app)
        type("hart", into: field("exam.system.craniosacral.note", in: app), in: app)
        XCTAssertFalse(app.descendants(matching: .any)["exam.system.craniosacral.open"].firstMatch.exists)
        let status = app.staticTexts["appointment.step.examination.status"]
        XCTAssertTrue(status.waitForExistence(timeout: 5))
        XCTAssertEqual(status.label, "In Arbeit")
        XCTAssertTrue(app.staticTexts["exam.open.craniosacral"].waitForNonExistence(timeout: 2))
        XCTAssertEqual(app.staticTexts["exam.open.parietal"].label, "Parietal")

        app.buttons["exam.test.add"].tap()
        let rowID = testRowID(in: app)
        XCTAssertTrue(app.staticTexts["exam.test.\(rowID).incomplete"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["exam.test.\(rowID).incomplete"].label, "Seite fehlt")
        type("LWS", into: field("exam.test.\(rowID).region", in: app), in: app)
        type("Federung", into: field("exam.test.\(rowID).name", in: app), in: app)
        app.buttons["exam.test.\(rowID).side.right"].tap()
        XCTAssertFalse(app.staticTexts["exam.test.\(rowID).incomplete"].waitForExistence(timeout: 2))
        app.buttons["exam.test.\(rowID).result.positive"].tap()
        type("endgradig", into: field("exam.test.\(rowID).resultText", in: app), in: app)

        type("L4", into: field("exam.spinal.segment", in: app), in: app)
        app.buttons["exam.spinal.motion.frs"].tap()
        app.buttons["exam.spinal.side.right"].tap()
        app.buttons["exam.spinal.add"].tap()
        let chip = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.spinal.chip.")).firstMatch
        XCTAssertTrue(chip.waitForExistence(timeout: 5))
        XCTAssertEqual(chip.label, "L4 FRS re")
        XCTAssertFalse(chip.label.contains("…"))
        let longName = app.staticTexts["exam.system.visceralAbdominalUrogenital.title"]
        XCTAssertTrue(longName.waitForExistence(timeout: 5))
        XCTAssertEqual(longName.label, "Viszeral, abdominal, urogenital")
        XCTAssertFalse(longName.label.contains("…"))

        app.buttons["appointment.step.anamnesis"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.anamnesis"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.examination"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["exam.screen"].firstMatch.waitForExistence(timeout: 5))
        dismissKeyboard(in: app)
        attach(app, name: "exam-grid-de")
    }

    func testSystemGridTestRowAndChipInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        openFreshExam(in: app)
        assertBlankExam(in: app, leading: "No selection", status: "Empty", openName: "Craniosacral")

        app.buttons["exam.system.craniosacral.state.finding"].tap()
        type("Inhibition", into: field("exam.system.craniosacral.quickTest", in: app), in: app)
        type("firm", into: field("exam.system.craniosacral.note", in: app), in: app)
        XCTAssertTrue(app.staticTexts["exam.open.craniosacral"].waitForNonExistence(timeout: 2))
        XCTAssertEqual(app.staticTexts["exam.open.parietal"].label, "Parietal")
        let rowID = addSidedTest(in: app, region: "Lumbar", name: "Spring", resultText: "end range")
        XCTAssertTrue(app.staticTexts["exam.test.\(rowID).incomplete"].waitForNonExistence(timeout: 2))
        type("L4", into: field("exam.spinal.segment", in: app), in: app)
        app.buttons["exam.spinal.motion.frs"].tap()
        app.buttons["exam.spinal.side.right"].tap()
        app.buttons["exam.spinal.add"].tap()
        let chip = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.spinal.chip.")).firstMatch
        XCTAssertTrue(chip.waitForExistence(timeout: 5))
        XCTAssertEqual(chip.label, "L4 FRS R")
        let longName = app.staticTexts["exam.system.visceralAbdominalUrogenital.title"]
        XCTAssertTrue(longName.waitForExistence(timeout: 5))
        XCTAssertEqual(longName.label, "Visceral, abdominal, urogenital")
        XCTAssertFalse(longName.label.contains("…"))
        app.buttons["appointment.step.anamnesis"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.anamnesis"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.examination"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["exam.screen"].firstMatch.waitForExistence(timeout: 5))
        dismissKeyboard(in: app)
        attach(app, name: "exam-grid-en")
    }

    func testHypothesisRanksInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        openFreshExam(in: app)
        let hypothesis = field("appointment.hypothesis", in: app)
        reveal(hypothesis, in: app)
        type("L4 hängt mit dem Nacken zusammen", into: hypothesis, in: app)
        app.buttons["exam.dysfunction.add"].tap()
        let first = dysfunctionID(in: app)
        type("L4", into: field("exam.dysfunction.\(first).structure", in: app), in: app)
        type("FR", into: field("exam.dysfunction.\(first).pattern", in: app), in: app)
        let suggestion = app.buttons["exam.dysfunction.\(first).suggestion.FRS"]
        XCTAssertTrue(suggestion.waitForExistence(timeout: 5))
        suggestion.tap()
        app.buttons["exam.dysfunction.\(first).rank.primary"].tap()
        app.buttons["exam.dysfunction.add"].tap()
        let rows = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.dysfunction.row."))
        let second = rows.allElementsBoundByIndex.map(\.identifier).compactMap { identifier -> String? in
            let id = String(identifier.dropFirst("exam.dysfunction.row.".count))
            return id == first ? nil : id
        }.first
        XCTAssertNotNil(second)
        let secondary = second ?? ""
        type("Zwerchfell", into: field("exam.dysfunction.\(secondary).structure", in: app), in: app)
        app.buttons["exam.dysfunction.\(secondary).rank.secondary"].tap()
        showHypothesisSentence(in: app)
        attach(app, name: "exam-hypothesis-de")
    }

    func testBlockedFinishInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        openFreshExam(in: app)
        app.buttons["appointment.complete"].tap()
        let missing = app.staticTexts["appointment.hypothesisMissing"].firstMatch
        XCTAssertTrue(missing.waitForExistence(timeout: 5))
        XCTAssertEqual(missing.label, "Arbeitshypothese fehlt")
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.hypothesis"].firstMatch.exists)
        XCTAssertTrue(field("appointment.hypothesis", in: app).exists)
        let status = app.descendants(matching: .any)["appointment.status"].firstMatch
        XCTAssertFalse(status.label.contains("Abgeschlossen"))
        attach(app, name: "exam-finish-blocked-de")
    }

    func testHypothesisRanksInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        openFreshExam(in: app)
        let hypothesis = field("appointment.hypothesis", in: app)
        reveal(hypothesis, in: app)
        type("L4 relates to the neck", into: hypothesis, in: app)
        app.buttons["exam.dysfunction.add"].tap()
        let first = dysfunctionID(in: app)
        type("L4", into: field("exam.dysfunction.\(first).structure", in: app), in: app)
        app.buttons["exam.dysfunction.\(first).rank.primary"].tap()
        app.buttons["exam.dysfunction.add"].tap()
        let secondary = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.dysfunction.row."))
            .allElementsBoundByIndex
            .map(\.identifier)
            .compactMap { identifier -> String? in
                let id = String(identifier.dropFirst("exam.dysfunction.row.".count))
                return id == first ? nil : id
            }
            .first ?? ""
        type("Diaphragm", into: field("exam.dysfunction.\(secondary).structure", in: app), in: app)
        app.buttons["exam.dysfunction.\(secondary).rank.secondary"].tap()
        showHypothesisSentence(in: app)
        attach(app, name: "exam-hypothesis-en")
    }

    func testBlockedFinishInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        openFreshExam(in: app)
        app.buttons["appointment.complete"].tap()
        let missing = app.staticTexts["appointment.hypothesisMissing"].firstMatch
        XCTAssertTrue(missing.waitForExistence(timeout: 5))
        XCTAssertEqual(missing.label, "Working hypothesis missing")
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.hypothesis"].firstMatch.exists)
        XCTAssertTrue(field("appointment.hypothesis", in: app).exists)
        attach(app, name: "exam-finish-blocked-en")
    }

    private func assertBlankExam(in app: XCUIApplication, leading: String, status: String, openName: String) {
        let reviewed = app.switches["exam.inspectionReviewed"]
        XCTAssertTrue(reviewed.waitForExistence(timeout: 5))
        XCTAssertEqual(reviewed.value as? String, "0")
        let state = app.buttons["exam.system.craniosacral.state.notAssessed"]
        XCTAssertTrue(state.waitForExistence(timeout: 5))
        XCTAssertTrue(state.isSelected)
        XCTAssertTrue(app.descendants(matching: .any)["exam.system.craniosacral.open"].firstMatch.exists)
        XCTAssertFalse(
            app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.test.row.")).firstMatch.exists
        )
        XCTAssertFalse(
            app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.spinal.chip.")).firstMatch.exists
        )
        XCTAssertFalse(
            app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.dysfunction.row.")).firstMatch.exists
        )
        let leadingControl = app.descendants(matching: .any)["exam.leadingSystem"].firstMatch
        XCTAssertTrue(leadingControl.waitForExistence(timeout: 5))
        let leadingText = "\(leadingControl.label) \(leadingControl.value ?? "")"
        XCTAssertTrue(leadingText.contains(leading), leadingText)
        XCTAssertTrue(field("appointment.hypothesis", in: app).exists)
        XCTAssertEqual(app.staticTexts["appointment.step.examination.status"].label, status)
        let open = app.staticTexts["exam.open.craniosacral"]
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        XCTAssertEqual(open.label, openName)
    }

    private func addSidedTest(in app: XCUIApplication, region: String, name: String, resultText: String) -> String {
        app.buttons["exam.test.add"].tap()
        let rowID = testRowID(in: app)
        type(region, into: field("exam.test.\(rowID).region", in: app), in: app)
        type(name, into: field("exam.test.\(rowID).name", in: app), in: app)
        app.buttons["exam.test.\(rowID).side.right"].tap()
        app.buttons["exam.test.\(rowID).result.positive"].tap()
        type(resultText, into: field("exam.test.\(rowID).resultText", in: app), in: app)
        return rowID
    }

    private func openFreshExam(in app: XCUIApplication) {
        let patient = app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch
        XCTAssertTrue(patient.waitForExistence(timeout: 30))
        patient.tap()
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.examination"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["exam.screen"].firstMatch.waitForExistence(timeout: 5))
    }

    private func testRowID(in app: XCUIApplication) -> String {
        let row = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.test.row."))
            .firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        return String(row.identifier.dropFirst("exam.test.row.".count))
    }

    private func dysfunctionID(in app: XCUIApplication) -> String {
        let row = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "exam.dysfunction.row."))
            .firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        return String(row.identifier.dropFirst("exam.dysfunction.row.".count))
    }

    private func field(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let textField = app.textFields[identifier]
        if textField.exists { return textField }
        let textView = app.textViews[identifier]
        if textView.exists { return textView }
        return app.descendants(matching: .any)[identifier].firstMatch
    }

    private func type(_ text: String, into element: XCUIElement, in app: XCUIApplication) {
        dismissKeyboard(in: app)
        reveal(element, in: app)
        element.tap()
        let landed = paste(text, into: element, in: app)
        let value = element.value as? String ?? ""
        XCTAssertTrue(landed, "Expected \(text) in \(element.identifier), value \(value)")
    }

    private func paste(_ text: String, into element: XCUIElement, in app: XCUIApplication) -> Bool {
        UIPasteboard.general.string = text
        replaceSelection(in: element)
        if waitForValue(text, on: element, timeout: 4) { return true }
        let value = element.value as? String ?? ""
        if value == text { return true }
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 1.2)
        for label in ["Paste", "Einsetzen"] {
            let item = app.menuItems[label]
            if item.waitForExistence(timeout: 1), item.isHittable {
                item.tap()
                return waitForValue(text, on: element, timeout: 2)
            }
            let button = app.buttons[label]
            if button.exists, button.isHittable {
                button.tap()
                return waitForValue(text, on: element, timeout: 2)
            }
        }
        return false
    }

    private func replaceSelection(in element: XCUIElement) {
        element.typeKey("a", modifierFlags: .command)
        element.typeKey("v", modifierFlags: .command)
    }

    private func waitForValue(_ text: String, on element: XCUIElement, timeout: TimeInterval) -> Bool {
        let pasted = NSPredicate(format: "value == %@", text)
        return XCTWaiter().wait(
            for: [XCTNSPredicateExpectation(predicate: pasted, object: element)],
            timeout: timeout
        ) == .completed
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.72))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.42))
        for _ in 0..<3 {
            if element.exists, element.isHittable { return }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
    }

    private func showHypothesisSentence(in app: XCUIApplication) {
        dismissKeyboard(in: app)
        let sentence = field("appointment.hypothesis", in: app)
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.55))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.72))
        for _ in 0..<4 {
            if sentence.exists, sentence.isHittable { return }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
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

    private func launch(language: String, locale: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(\(language))",
            "-AppleLocale", locale,
            "-uiTestDistribution", "hidden",
            "-uiTestFixtures",
            "-uiTestUnlocked",
            "-uiTestPatientSeed"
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
