import UIKit
import XCTest

@MainActor
final class CoreFlowPolishScreenshotsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCoreFlowPolishSurfacesInGerman() {
        captureSurfaces(language: "de", locale: "de_DE", suffix: "de")
    }

    func testCoreFlowPolishSurfacesInEnglish() {
        captureSurfaces(language: "en", locale: "en_US", suffix: "en")
    }

    private func captureSurfaces(language: String, locale: String, suffix: String) {
        let listApp = launch(language: language, locale: locale, seed: true)
        XCTAssertTrue(listApp.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch.waitForExistence(timeout: 30))
        setOrientation(.portrait, in: listApp)
        capture(listApp, name: "sidebar-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: listApp)
        XCTAssertTrue(listApp.descendants(matching: .any)["patient.list"].firstMatch.waitForExistence(timeout: 5))
        capture(listApp, name: "sidebar-landscape-\(suffix)")

        let app = launch(language: language, locale: locale, seed: true)
        openFollowUp(in: app)
        app.buttons["appointment.step.visual"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch.waitForExistence(timeout: 5))
        setOrientation(.portrait, in: app)
        capture(app, name: "step2-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "step2-landscape-\(suffix)")

        setOrientation(.portrait, in: app)
        app.buttons["appointment.step.therapy"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "safety-checklist-portrait-\(suffix)")
        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        capture(app, name: "safety-checklist-landscape-\(suffix)")
        setOrientation(.portrait, in: app)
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
