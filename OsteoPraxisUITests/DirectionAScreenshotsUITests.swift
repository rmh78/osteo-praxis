import UIKit
import XCTest

@MainActor
final class DirectionAScreenshotsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testDirectionASurfacesInGerman() {
        captureSurfaces(language: "de", locale: "de_DE", suffix: "de")
    }

    func testDirectionASurfacesInEnglish() {
        captureSurfaces(language: "en", locale: "en_US", suffix: "en")
    }

    func testSafetyDecisionShowsSelectedState() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openTheoNow(in: app)
        app.buttons["appointment.step.therapy"].tap()
        answer("nightPain", "yes", in: app)
        let treat = app.descendants(matching: .any)["safety.decision.treat"].firstMatch
        reveal(treat, in: app)
        treat.tap()
        XCTAssertTrue(treat.waitForExistence(timeout: 5))
        XCTAssertTrue(treat.isSelected)
        XCTAssertTrue(app.descendants(matching: .any)["safety.decision.treat.selected"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["safety.decision.refer"].firstMatch.isSelected)
    }

    func testStepsKeepDirectionAControls() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openFollowUp(in: app)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.anamnesis"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.dictate"].firstMatch.exists)
        XCTAssertTrue(field("appointment.field.chiefComplaint", in: app).exists)

        app.buttons["appointment.step.visual"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["appointment.inspection.view.front"].exists)

        app.buttons["appointment.step.examination"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["exam.screen"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["exam.system.craniosacral.state.notAssessed"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["exam.system.craniosacral.state.unremarkable"].exists)
        XCTAssertTrue(app.buttons["exam.system.craniosacral.state.finding"].exists)

        app.buttons["appointment.step.therapy"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
    }

    private func captureSurfaces(language: String, locale: String, suffix: String) {
        let editorApp = launch(language: language, locale: locale, seed: false)
        XCTAssertTrue(editorApp.buttons["patient.add"].waitForExistence(timeout: 30))
        editorApp.buttons["patient.add"].tap()
        XCTAssertTrue(editorApp.textFields["patient.name"].waitForExistence(timeout: 5))
        capture(editorApp, name: "patient-editor-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: editorApp)
        XCTAssertTrue(editorApp.textFields["patient.name"].waitForExistence(timeout: 5))
        capture(editorApp, name: "patient-editor-landscape-\(suffix)")
        editorApp.buttons["patient.cancel"].tap()

        let app = launch(language: language, locale: locale, seed: true)
        openFollowUp(in: app)
        captureStep(app, step: "appointment.step.anamnesis", marker: "appointment.phase.anamnesis", name: "step1", suffix: suffix)
        captureStep(app, step: "appointment.step.visual", marker: "appointment.inspection.sketch", name: "step2", suffix: suffix)
        captureStep(app, step: "appointment.step.examination", marker: "exam.screen", name: "step3", suffix: suffix)

        setOrientation(.portrait, in: app)
        openTherapy(in: app)
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "safety-checklist-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "safety-checklist-landscape-\(suffix)")

        let confirm = app.buttons["safety.confirmUnchanged"]
        reveal(confirm, in: app)
        confirm.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.waitForExistence(timeout: 5))
        setOrientation(.portrait, in: app)
        capture(app, name: "step4-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.phase.treatment"].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "step4-landscape-\(suffix)")
        setOrientation(.portrait, in: app)
    }

    private func openTherapy(in app: XCUIApplication) {
        let therapy = app.buttons["appointment.step.therapy"]
        XCTAssertTrue(therapy.waitForExistence(timeout: 5))
        therapy.tap()
        let checklist = app.descendants(matching: .any)["safety.checklist"].firstMatch
        if checklist.waitForExistence(timeout: 2) { return }
        XCTAssertTrue(therapy.waitForExistence(timeout: 2))
        therapy.tap()
    }

    private func captureStep(
        _ app: XCUIApplication,
        step: String,
        marker: String,
        name: String,
        suffix: String
    ) {
        setOrientation(.portrait, in: app)
        let button = app.buttons[step]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.tap()
        XCTAssertTrue(app.descendants(matching: .any)[marker].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "\(name)-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(app.descendants(matching: .any)[marker].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(button.isHittable)
        capture(app, name: "\(name)-landscape-\(suffix)")
    }

    private func setOrientation(_ orientation: UIDeviceOrientation, in app: XCUIApplication) {
        XCUIDevice.shared.orientation = orientation
        let window = app.windows.firstMatch
        let wantsLandscape = orientation.isLandscape
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline {
            let frame = window.frame
            if (frame.width > frame.height) == wantsLandscape { return }
            RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        }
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

    private func openTheoNow(in app: XCUIApplication) {
        let row = app.descendants(matching: .any)["patient.row.Theo Müller"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        let now = app.buttons["appointment.now"]
        XCTAssertTrue(now.waitForExistence(timeout: 5))
        now.tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
    }

    private func answer(_ key: String, _ state: String, in app: XCUIApplication) {
        let button = app.descendants(matching: .any)["safety.answer.\(key).\(state)"].firstMatch
        reveal(button, in: app)
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.tap()
    }

    private func field(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let textField = app.textFields[identifier]
        if textField.exists { return textField }
        let textView = app.textViews[identifier]
        if textView.exists { return textView }
        return app.descendants(matching: .any)[identifier].firstMatch
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.78))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.28))
        for _ in 0..<12 {
            if element.exists, element.isHittable { return }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
        XCTAssertTrue(element.waitForExistence(timeout: 2))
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

    private func capture(_ app: XCUIApplication, name: String) {
        let shot = XCTAttachment(image: uprightScreenshot(in: app))
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func uprightScreenshot(in app: XCUIApplication) -> UIImage {
        let image = normalized(XCUIScreen.main.screenshot().image)
        let window = app.windows.firstMatch.frame
        let wantsLandscape = window.width > window.height
        let imageIsLandscape = image.size.width > image.size.height
        guard wantsLandscape != imageIsLandscape else { return image }
        return rotateCounterclockwise(image)
    }

    private func normalized(_ image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        let renderer = UIGraphicsImageRenderer(size: image.size, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    private func rotateCounterclockwise(_ image: UIImage) -> UIImage {
        let size = CGSize(width: image.size.height, height: image.size.width)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { context in
            context.cgContext.translateBy(x: size.width / 2, y: size.height / 2)
            context.cgContext.rotate(by: -CGFloat.pi / 2)
            image.draw(in: CGRect(
                x: -image.size.width / 2,
                y: -image.size.height / 2,
                width: image.size.width,
                height: image.size.height
            ))
        }
    }
}
