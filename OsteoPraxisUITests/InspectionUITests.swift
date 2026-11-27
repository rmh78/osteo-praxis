import UIKit
import XCTest

@MainActor
final class InspectionUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testInspectionPinsInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        openInspection(in: app)

        let female = app.buttons["appointment.inspection.figure.female"]
        XCTAssertTrue(female.waitForExistence(timeout: 5))
        XCTAssertEqual(female.label, "Frau")

        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        let edgeR = app.staticTexts["appointment.inspection.edge.r"]
        let edgeL = app.staticTexts["appointment.inspection.edge.l"]
        XCTAssertTrue(edgeR.waitForExistence(timeout: 5))
        XCTAssertTrue(edgeL.exists)
        XCTAssertEqual(edgeR.label, "R")
        XCTAssertEqual(edgeL.label, "L")

        tapSketch(sketch, x: 0.25, y: 0.4, in: app)
        let rightSide = app.descendants(matching: .any)["appointment.inspection.side.right"].firstMatch
        XCTAssertTrue(
            rightSide.waitForExistence(timeout: 5),
            "frame \(sketch.frame) value \(sketch.value ?? "")"
        )
        XCTAssertTrue(row(in: app).waitForExistence(timeout: 5))

        app.buttons["appointment.inspection.view.side"].tap()
        let sketchAfter = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketchAfter.waitForExistence(timeout: 5))
        tapSketch(sketchAfter, x: 0.5, y: 0.4, in: app)
        let required = app.staticTexts["appointment.inspection.side.required"]
        XCTAssertTrue(required.waitForExistence(timeout: 5))
        XCTAssertEqual(required.label, "Patientenseite wählen")

        app.buttons["appointment.inspection.side.left"].tap()
        XCTAssertFalse(required.waitForExistence(timeout: 1))

        type("ruhig", into: field("appointment.inspection.breathing", in: app), in: app)
        type("unauffällig", into: field("appointment.inspection.skin", in: app), in: app)
        app.buttons["appointment.inspection.direction.feetToHead"].tap()
        app.buttons["appointment.inspection.posture.unremarkable"].tap()
        dismissKeyboard(in: app)
        attach(app, name: "inspection-body-sketch-de")

        app.buttons["appointment.inspection.delete"].tap()
        XCTAssertFalse(row(in: app).waitForExistence(timeout: 2))
    }

    func testInspectionPinsInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        openInspection(in: app)

        let front = app.buttons["appointment.inspection.view.front"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        XCTAssertEqual(front.label, "Front")

        let male = app.buttons["appointment.inspection.figure.male"]
        XCTAssertTrue(male.waitForExistence(timeout: 5))
        XCTAssertEqual(male.label, "Male")
        male.tap()

        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        tapSketch(sketch, x: 0.25, y: 0.4, in: app)
        XCTAssertTrue(row(in: app).waitForExistence(timeout: 5), app.debugDescription)

        let patientSide = app.staticTexts["appointment.inspection.side.label"]
        reveal(patientSide, in: app)
        XCTAssertTrue(patientSide.waitForExistence(timeout: 5))
        XCTAssertEqual(patientSide.label, "Patient side")

        let breathing = field("appointment.inspection.breathing", in: app)
        reveal(breathing, in: app)
        XCTAssertTrue(breathing.waitForExistence(timeout: 5))
        XCTAssertEqual(breathing.label, "Breathing")
        type("quiet", into: breathing, in: app)

        let skin = field("appointment.inspection.skin", in: app)
        reveal(skin, in: app)
        XCTAssertTrue(skin.waitForExistence(timeout: 5))
        XCTAssertEqual(skin.label, "Skin")
        type("even", into: skin, in: app)

        app.buttons["appointment.inspection.direction.feetToHead"].tap()
        app.buttons["appointment.inspection.posture.anterior"].tap()
        dismissKeyboard(in: app)
        attach(app, name: "inspection-body-sketch-en")
    }

    private func tapSketch(_ sketch: XCUIElement, x: CGFloat, y: CGFloat, in app: XCUIApplication) {
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        let frame = sketch.frame
        if frame.width > 10, frame.height > 10 {
            let origin = app.windows.firstMatch.coordinate(withNormalizedOffset: .zero)
            origin.withOffset(
                CGVector(dx: frame.minX + frame.width * x, dy: frame.minY + frame.height * y)
            ).tap()
        } else {
            sketch.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
        }
        if !row(in: app).waitForExistence(timeout: 1) {
            sketch.tap()
        }
    }

    private func row(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "appointment.inspection.row.")
        ).firstMatch
    }

    private func openInspection(in app: XCUIApplication) {
        let patient = app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch
        XCTAssertTrue(patient.waitForExistence(timeout: 30))
        patient.tap()
        let followUp = app.descendants(matching: .any)["appointment.row.followUp"].firstMatch
        XCTAssertTrue(followUp.waitForExistence(timeout: 5))
        followUp.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.visual"].tap()
        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        if !sketch.waitForExistence(timeout: 5) {
            let shot = XCTAttachment(screenshot: app.screenshot())
            shot.name = "missing-sketch"
            shot.lifetime = .keepAlways
            add(shot)
            XCTFail(app.debugDescription)
            return
        }
    }

    private func field(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let textField = app.textFields[identifier]
        if textField.exists { return textField }
        let textView = app.textViews[identifier]
        if textView.exists { return textView }
        return app.descendants(matching: .any)[identifier].firstMatch
    }

    private func type(_ text: String, into element: XCUIElement, in app: XCUIApplication) {
        focus(element, in: app)
        XCTAssertTrue(paste(text, into: element, in: app), "value \(element.value ?? "")")
        dismissKeyboard(in: app)
    }

    private func focus(_ element: XCUIElement, in app: XCUIApplication) {
        dismissKeyboard(in: app)
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.55))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.28))
        for _ in 0..<8 {
            if element.exists, element.isHittable,
               element.frame.midY > 180, element.frame.midY < window.frame.height * 0.40 {
                break
            }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        _ = app.keyboards.firstMatch.waitForExistence(timeout: 3)
    }

    private func paste(_ text: String, into element: XCUIElement, in app: XCUIApplication) -> Bool {
        UIPasteboard.general.string = text
        element.typeKey("v", modifierFlags: .command)
        if waitForValue(text, on: element, timeout: 1.5) { return true }
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 1.2)
        for label in ["Paste", "Einsetzen"] {
            let item = app.menuItems[label]
            if item.waitForExistence(timeout: 1), item.isHittable {
                item.tap()
                return waitForValue(text, on: element, timeout: 1.5)
            }
            let button = app.buttons[label]
            if button.exists, button.isHittable {
                button.tap()
                return waitForValue(text, on: element, timeout: 1.5)
            }
        }
        return false
    }

    private func waitForValue(_ text: String, on element: XCUIElement, timeout: TimeInterval) -> Bool {
        let pasted = NSPredicate(format: "value == %@", text)
        return XCTWaiter().wait(
            for: [XCTNSPredicateExpectation(predicate: pasted, object: element)],
            timeout: timeout
        ) == .completed
    }

    private func dismissKeyboard(in app: XCUIApplication) {
        guard app.keyboards.element.exists else { return }
        let start = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.62))
        let end = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.48))
        start.press(forDuration: 0.05, thenDragTo: end)
        let hide = app.keyboards.buttons["Tastatur ausblenden"]
        let hideEnglish = app.keyboards.buttons["Hide keyboard"]
        if hide.exists, hide.isHittable {
            hide.tap()
        } else if hideEnglish.exists, hideEnglish.isHittable {
            hideEnglish.tap()
        }
        _ = app.keyboards.element.waitForNonExistence(timeout: 2)
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.78))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.28))
        for _ in 0..<3 {
            if element.exists, element.isHittable { return }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
        XCTAssertTrue(element.waitForExistence(timeout: 2))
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
