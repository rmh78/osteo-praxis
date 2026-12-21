import UIKit
import XCTest

@MainActor
final class CoreFlowPolishUITests: XCTestCase {
    private let germanCategories = [
        "postureAsymmetry": "Haltung / Asymmetrie",
        "scar": "Narbe",
        "skinChange": "Hautveränderung",
        "swellingEdema": "Schwellung / Ödem",
        "tissueRelief": "Gewebe / Relief",
        "guardingMovement": "Schonhaltung / Bewegung"
    ]

    private let englishCategories = [
        "postureAsymmetry": "Posture / Asymmetry",
        "scar": "Scar",
        "skinChange": "Skin change",
        "swellingEdema": "Swelling / Edema",
        "tissueRelief": "Tissue / Relief",
        "guardingMovement": "Guarding / Movement"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testStep2LandscapeKeepsSketchAndFullChipLabelsInGerman() {
        assertStep2Layout(language: "de", locale: "de_DE", labels: germanCategories)
    }

    func testStep2LandscapeKeepsSketchAndFullChipLabelsInEnglish() {
        assertStep2Layout(language: "en", locale: "en_US", labels: englishCategories)
    }

    func testSafetyChecklistUsesTwoColumnsInLandscape() {
        let app = launch(language: "de", locale: "de_DE", seed: true)
        openFollowUp(in: app)
        app.buttons["appointment.step.therapy"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))

        setOrientation(.portrait, in: app)
        let portraitItem = app.descendants(matching: .any)["safety.item.nightPain"].firstMatch
        let portraitPrior = app.descendants(matching: .any)["safety.prior"].firstMatch
        reveal(portraitPrior, in: app)
        XCTAssertTrue(portraitPrior.waitForExistence(timeout: 5))
        reveal(portraitItem, in: app)
        XCTAssertTrue(portraitItem.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(portraitItem.frame.minY, portraitPrior.frame.minY)

        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["safety.checklist"].firstMatch.waitForExistence(timeout: 5))
        let item = app.descendants(matching: .any)["safety.item.nightPain"].firstMatch
        let prior = app.descendants(matching: .any)["safety.prior"].firstMatch
        XCTAssertTrue(item.waitForExistence(timeout: 5))
        XCTAssertTrue(prior.waitForExistence(timeout: 5))
        XCTAssertLessThan(item.frame.midX, prior.frame.midX)
        XCTAssertTrue(item.isHittable)
        XCTAssertTrue(app.buttons["appointment.step.therapy"].isHittable)
        let notAssessed = app.descendants(matching: .any)["safety.answer.nightPain.notAssessed"].firstMatch
        XCTAssertTrue(notAssessed.waitForExistence(timeout: 5))
        XCTAssertEqual(notAssessed.label, "Nicht erhoben")
        XCTAssertFalse(notAssessed.label.contains("…"))

        answer("nightPain", "yes", in: app)
        let treat = app.descendants(matching: .any)["safety.decision.treat"].firstMatch
        XCTAssertTrue(treat.waitForExistence(timeout: 5))
        XCTAssertLessThan(treat.frame.midX, prior.frame.midX)
        treat.tap()
        XCTAssertTrue(treat.isSelected)
        XCTAssertTrue(app.descendants(matching: .any)["safety.decision.treat.selected"].firstMatch.waitForExistence(timeout: 5))
        setOrientation(.portrait, in: app)
    }

    func testSidebarTitleAndSettingsFromOverflowInGerman() {
        assertSidebar(language: "de", locale: "de_DE", title: "Patienten", more: "Mehr")
    }

    func testSidebarTitleAndSettingsFromOverflowInEnglish() {
        assertSidebar(language: "en", locale: "en_US", title: "Patients", more: "More")
    }

    private func assertStep2Layout(language: String, locale: String, labels: [String: String]) {
        let app = launch(language: language, locale: locale, seed: true)
        openFollowUp(in: app)
        app.buttons["appointment.step.visual"].tap()
        let sketch = app.descendants(matching: .any)["appointment.inspection.sketch"].firstMatch
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))

        setOrientation(.portrait, in: app)
        assertChipLabels(labels, in: app)
        let portraitChip = app.buttons["appointment.inspection.category.guardingMovement"]
        XCTAssertTrue(portraitChip.waitForExistence(timeout: 5))
        XCTAssertLessThan(portraitChip.frame.maxY, sketch.frame.minY + 8)

        setOrientation(.landscapeLeft, in: app)
        XCTAssertTrue(sketch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["appointment.step.visual"].isHittable)
        XCTAssertFalse(app.buttons["appointment.inspection.figure.female"].exists)
        XCTAssertFalse(app.buttons["appointment.inspection.figure.male"].exists)
        XCTAssertTrue(app.buttons["appointment.inspection.view.front"].exists)
        assertChipLabels(labels, in: app)

        let landscapeChip = app.buttons["appointment.inspection.category.guardingMovement"]
        XCTAssertTrue(landscapeChip.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(landscapeChip.frame.midX, sketch.frame.midX)
        XCTAssertGreaterThan(sketch.frame.height, 300)
        XCTAssertGreaterThan(sketch.frame.height, landscapeChip.frame.height * 4)
        let view = app.buttons["appointment.inspection.view.front"]
        let leftCardHeight = sketch.frame.maxY - view.frame.minY
        XCTAssertGreaterThan(sketch.frame.height / leftCardHeight, 0.55)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.edge.r"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["appointment.inspection.edge.l"].firstMatch.exists)
        setOrientation(.portrait, in: app)
    }

    private func assertChipLabels(_ labels: [String: String], in app: XCUIApplication) {
        for (rawValue, label) in labels {
            let chip = app.buttons["appointment.inspection.category.\(rawValue)"]
            XCTAssertTrue(chip.waitForExistence(timeout: 5), rawValue)
            XCTAssertEqual(chip.label, label)
            XCTAssertFalse(chip.label.contains("…"), chip.label)
            XCTAssertFalse(chip.label.contains("..."), chip.label)
        }
    }

    private func assertSidebar(language: String, locale: String, title: String, more: String) {
        let app = launch(language: language, locale: locale, seed: true)
        XCTAssertTrue(app.descendants(matching: .any)["patient.row.Ada Beispiel"].firstMatch.waitForExistence(timeout: 30))

        for orientation in [UIDeviceOrientation.portrait, .landscapeLeft] {
            setOrientation(orientation, in: app)
            let titleElement = app.navigationBars.staticTexts[title]
            XCTAssertTrue(titleElement.waitForExistence(timeout: 5), title)
            XCTAssertEqual(titleElement.label, title)
            XCTAssertFalse(titleElement.label.contains("…"))
            XCTAssertGreaterThan(titleElement.frame.width, 50)
            XCTAssertTrue(app.buttons["patient.add"].exists)
            let moreButton = app.descendants(matching: .any)["patient.more"].firstMatch
            XCTAssertTrue(moreButton.waitForExistence(timeout: 5))
            XCTAssertEqual(moreButton.label, more)
            XCTAssertFalse(app.buttons["settings.open"].exists)
        }

        openSettings(in: app)
        XCTAssertTrue(app.descendants(matching: .any)["settings.screen"].firstMatch.waitForExistence(timeout: 5))
        setOrientation(.portrait, in: app)
    }

    private func openSettings(in app: XCUIApplication) {
        let more = app.descendants(matching: .any)["patient.more"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 5))
        more.tap()
        let settings = app.descendants(matching: .any)["settings.open"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
    }

    private func answer(_ key: String, _ state: String, in app: XCUIApplication) {
        let button = app.descendants(matching: .any)["safety.answer.\(key).\(state)"].firstMatch
        reveal(button, in: app)
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.tap()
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
}
