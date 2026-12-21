import UIKit
import XCTest

@MainActor
final class PatientGenderScreenshotsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testPatientGenderSurfacesInGerman() {
        captureSurfaces(language: "de", locale: "de_DE", suffix: "de")
    }

    func testPatientGenderSurfacesInEnglish() {
        captureSurfaces(language: "en", locale: "en_US", suffix: "en")
    }

    private func captureSurfaces(language: String, locale: String, suffix: String) {
        let editorApp = launch(language: language, locale: locale, seed: true)
        XCTAssertTrue(editorApp.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch.waitForExistence(timeout: 30))
        editorApp.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch.tap()
        XCTAssertTrue(editorApp.buttons["patient.edit"].waitForExistence(timeout: 5))
        editorApp.buttons["patient.edit"].tap()
        XCTAssertTrue(editorApp.buttons["patient.gender.female"].waitForExistence(timeout: 5))
        capture(editorApp, name: "patient-editor-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: editorApp)
        XCTAssertTrue(editorApp.buttons["patient.gender.female"].waitForExistence(timeout: 5))
        capture(editorApp, name: "patient-editor-landscape-\(suffix)")
        editorApp.buttons["patient.cancel"].tap()
        setOrientation(.portrait, in: editorApp)

        captureStep2(
            language: language,
            locale: locale,
            suffix: suffix,
            patient: "Ada Beispiel",
            figure: "female",
            name: "step2-female"
        )
        captureStep2(
            language: language,
            locale: locale,
            suffix: suffix,
            patient: "Theo Müller",
            figure: "male",
            name: "step2-male"
        )
    }

    private func captureStep2(
        language: String,
        locale: String,
        suffix: String,
        patient: String,
        figure: String,
        name: String
    ) {
        let app = launch(language: language, locale: locale, seed: true)
        let row = app.descendants(matching: .any)["patient.row.\(patient)"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30))
        row.tap()
        if patient == "Ada Beispiel" {
            let followUp = app.descendants(matching: .any)["appointment.row.followUp"].firstMatch
            XCTAssertTrue(followUp.waitForExistence(timeout: 5))
            followUp.tap()
        } else {
            let now = app.buttons["appointment.now"]
            XCTAssertTrue(now.waitForExistence(timeout: 5))
            now.tap()
        }
        XCTAssertTrue(app.descendants(matching: .any)["appointment.screen"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["appointment.step.visual"].tap()
        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.bodyFigure.\(figure)"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["appointment.inspection.figure.female"].exists)
        XCTAssertFalse(app.buttons["appointment.inspection.figure.male"].exists)
        capture(app, name: "\(name)-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        capture(app, name: "\(name)-landscape-\(suffix)")
        setOrientation(.portrait, in: app)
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
