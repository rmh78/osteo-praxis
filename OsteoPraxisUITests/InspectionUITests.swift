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

        XCTAssertFalse(app.buttons["appointment.inspection.figure.female"].exists)
        XCTAssertFalse(app.buttons["appointment.inspection.figure.male"].exists)

        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.bodyFigure.female"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(sketch.value as? String, "0")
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
        assertEditorRow(
            in: app,
            left: "Links",
            right: "Rechts",
            midline: "Mittellinie",
            bilateral: "Beidseitig"
        )

        let pinID = rowPinID(in: app)
        tapSide("bilateral", in: app)
        assertFrontPair(pinID: pinID, in: app)
        tapSide("left", in: app)
        XCTAssertTrue(element("appointment.inspection.pin.\(pinID).stored", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("appointment.inspection.pin.\(pinID).mirror", in: app).waitForExistence(timeout: 1))
        tapSide("bilateral", in: app)
        app.buttons["appointment.inspection.category.guardingMovement"].tap()
        assertEditorRow(
            in: app,
            left: "Links",
            right: "Rechts",
            midline: "Mittellinie",
            bilateral: "Beidseitig"
        )
        attach(app, name: "inspection-pin-layout-bilateral-de")

        app.buttons["appointment.inspection.view.side"].tap()
        let sketchAfter = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketchAfter.waitForExistence(timeout: 5))
        tapSketch(sketchAfter, x: 0.5, y: 0.4, in: app)
        let required = app.staticTexts["appointment.inspection.side.required"]
        XCTAssertTrue(required.waitForExistence(timeout: 5))
        XCTAssertEqual(required.label, "Patientenseite wählen")

        tapSide("bilateral", in: app)
        XCTAssertFalse(required.waitForExistence(timeout: 1))
        let sideID = rowPinID(in: app)
        XCTAssertTrue(element("appointment.inspection.pin.\(sideID).badge", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("appointment.inspection.pin.\(sideID).mirror", in: app).exists)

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

        XCTAssertFalse(app.buttons["appointment.inspection.figure.female"].exists)
        XCTAssertFalse(app.buttons["appointment.inspection.figure.male"].exists)

        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.bodyFigure.female"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(sketch.value as? String, "0")
        tapSketch(sketch, x: 0.25, y: 0.4, in: app)
        XCTAssertTrue(row(in: app).waitForExistence(timeout: 5), app.debugDescription)
        assertEditorRow(
            in: app,
            left: "Left",
            right: "Right",
            midline: "Midline",
            bilateral: "Bilateral"
        )

        let patientSide = app.descendants(matching: .any)["appointment.inspection.side.label"].firstMatch
        reveal(patientSide, in: app)
        XCTAssertTrue(patientSide.waitForExistence(timeout: 5))
        XCTAssertEqual(patientSide.label, "Patient side")

        let pinID = rowPinID(in: app)
        tapSide("bilateral", in: app)
        assertFrontPair(pinID: pinID, in: app)
        tapSide("left", in: app)
        XCTAssertTrue(element("appointment.inspection.pin.\(pinID).stored", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("appointment.inspection.pin.\(pinID).mirror", in: app).waitForExistence(timeout: 1))
        tapSide("bilateral", in: app)
        app.buttons["appointment.inspection.category.guardingMovement"].tap()
        assertEditorRow(
            in: app,
            left: "Left",
            right: "Right",
            midline: "Midline",
            bilateral: "Bilateral"
        )
        attach(app, name: "inspection-pin-layout-bilateral-en")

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

    private func rowPinID(in app: XCUIApplication) -> String {
        let identifier = row(in: app).identifier
        let prefix = "appointment.inspection.row."
        XCTAssertTrue(identifier.hasPrefix(prefix), identifier)
        return String(identifier.dropFirst(prefix.count))
    }

    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let matches = app.descendants(matching: .any).matching(identifier: identifier)
        var best = matches.firstMatch
        var bestArea = CGFloat.greatestFiniteMagnitude
        for index in 0..<min(matches.count, 8) {
            let item = matches.element(boundBy: index)
            guard item.exists else { continue }
            let area = item.frame.width * item.frame.height
            if area > 1, area < bestArea {
                best = item
                bestArea = area
            }
        }
        return best
    }

    private func editor(in app: XCUIApplication) -> XCUIElement {
        element("appointment.inspection.editor.\(rowPinID(in: app))", in: app)
    }

    private func visible(_ identifier: String, in editor: XCUIElement, app: XCUIApplication) -> XCUIElement {
        let matches = app.descendants(matching: .any).matching(identifier: identifier)
        var fallback = matches.firstMatch
        for index in 0..<min(matches.count, 12) {
            let item = matches.element(boundBy: index)
            guard item.exists else { continue }
            let frame = item.frame
            if frame.width > 1, frame.height > 1, editor.frame.intersects(frame) {
                return item
            }
            if frame.width > fallback.frame.width {
                fallback = item
            }
        }
        return fallback
    }

    private func tapSide(_ rawValue: String, in app: XCUIApplication) {
        let editor = editor(in: app)
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        visible("appointment.inspection.side.\(rawValue)", in: editor, app: app).tap()
    }

    private func assertEditorRow(
        in app: XCUIApplication,
        left: String,
        right: String,
        midline: String,
        bilateral: String
    ) {
        let editor = editor(in: app)
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        XCTAssertLessThan(editor.frame.height, 56)

        let menu = visible("appointment.inspection.category.menu", in: editor, app: app)
        let leftButton = visible("appointment.inspection.side.left", in: editor, app: app)
        let rightButton = visible("appointment.inspection.side.right", in: editor, app: app)
        let midlineButton = visible("appointment.inspection.side.midline", in: editor, app: app)
        let bilateralButton = visible("appointment.inspection.side.bilateral", in: editor, app: app)
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        XCTAssertTrue(leftButton.waitForExistence(timeout: 5))

        let midYs = [menu, leftButton, rightButton, midlineButton, bilateralButton].map(\.frame.midY)
        let spread = (midYs.max() ?? 0) - (midYs.min() ?? 0)
        XCTAssertLessThanOrEqual(spread, 8, "midY \(midYs)")

        XCTAssertGreaterThanOrEqual(menu.frame.minX, editor.frame.minX - 1)
        XCTAssertLessThanOrEqual(bilateralButton.frame.maxX, editor.frame.maxX + 1)

        XCTAssertEqual(leftButton.label, left)
        XCTAssertEqual(rightButton.label, right)
        XCTAssertEqual(midlineButton.label, midline)
        XCTAssertEqual(bilateralButton.label, bilateral)
        for button in [leftButton, rightButton, midlineButton, bilateralButton] {
            XCTAssertFalse(button.label.contains("…"), button.label)
            XCTAssertFalse(button.label.contains("..."), button.label)
        }
    }

    private func assertFrontPair(pinID: String, in app: XCUIApplication) {
        let stored = element("appointment.inspection.pin.\(pinID).stored", in: app)
        let mirror = element("appointment.inspection.pin.\(pinID).mirror", in: app)
        XCTAssertTrue(stored.waitForExistence(timeout: 5), app.debugDescription)
        XCTAssertTrue(mirror.waitForExistence(timeout: 5), app.debugDescription)
        let sketch = element("appointment.inspection.sketch", in: app)
        XCTAssertLessThan(
            stored.frame.midX,
            sketch.frame.midX,
            "stored \(stored.frame) mirror \(mirror.frame) sketch \(sketch.frame)"
        )
        XCTAssertGreaterThan(
            mirror.frame.midX,
            sketch.frame.midX,
            "stored \(stored.frame) mirror \(mirror.frame) sketch \(sketch.frame)"
        )
        XCTAssertLessThanOrEqual(abs(stored.frame.midY - mirror.frame.midY), 8)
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
        replaceSelection(in: element)
        if waitForValue(text, on: element, timeout: 4) { return true }
        let value = element.value as? String ?? ""
        if value == text { return true }
        if value == text + text {
            replaceSelection(in: element)
            return waitForValue(text, on: element, timeout: 3)
        }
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
