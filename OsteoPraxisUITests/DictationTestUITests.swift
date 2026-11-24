import XCTest

@MainActor
final class DictationTestUITests: XCTestCase {
    private let fields = [
        "chiefComplaint",
        "sinceWhen",
        "trigger",
        "localisation",
        "painIntensity",
        "character",
        "aggravatingFactors",
        "relievingFactors"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLockScreenInGerman() {
        let app = launch(language: "de", locale: "de_DE", unlocked: false, extra: ["-uiTestBiometry", "touchID"])
        let title = app.staticTexts["lock.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(title.label, "Osteo Praxis ist gesperrt.")
        XCTAssertEqual(app.staticTexts["lock.body"].label, "Entsperre mit Touch ID oder dem Gerätecode.")
        XCTAssertTrue(app.buttons["lock.unlock"].exists)
        XCTAssertFalse(app.buttons["lock.settings"].exists)
        XCTAssertFalse(app.buttons["dictation.record"].exists)
        attach(app, name: "lock-de")
    }

    func testLockScreenInEnglish() {
        let app = launch(language: "en", locale: "en_US", unlocked: false, extra: ["-uiTestBiometry", "touchID"])
        let title = app.staticTexts["lock.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(title.label, "Osteo Praxis is locked.")
        XCTAssertEqual(app.staticTexts["lock.body"].label, "Unlock with Touch ID or the device passcode.")
        XCTAssertTrue(app.buttons["lock.unlock"].exists)
        XCTAssertFalse(app.buttons["lock.settings"].exists)
        attach(app, name: "lock-en")
    }

    func testMissingPasscodeInGerman() {
        let app = launch(language: "de", locale: "de_DE", unlocked: false, extra: ["-uiTestPasscodeMissing"])
        let title = app.staticTexts["lock.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(
            app.staticTexts["lock.passcodeMissing"].label,
            "Ohne Gerätecode bleibt Osteo Praxis gesperrt. Lege in den Einstellungen einen Code fest."
        )
        XCTAssertTrue(app.buttons["lock.settings"].exists)
        XCTAssertEqual(app.buttons["lock.settings"].label, "Einstellungen öffnen")
        XCTAssertFalse(app.buttons["lock.unlock"].exists)
        XCTAssertFalse(app.buttons["dictation.record"].exists)
        attach(app, name: "lock-passcode-de")
    }

    func testMissingPasscodeInEnglish() {
        let app = launch(language: "en", locale: "en_US", unlocked: false, extra: ["-uiTestPasscodeMissing"])
        let title = app.staticTexts["lock.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(
            app.staticTexts["lock.passcodeMissing"].label,
            "Osteo Praxis stays locked until this iPad has a passcode. Set a passcode in Settings."
        )
        XCTAssertTrue(app.buttons["lock.settings"].exists)
        XCTAssertEqual(app.buttons["lock.settings"].label, "Open Settings")
        XCTAssertFalse(app.buttons["lock.unlock"].exists)
        attach(app, name: "lock-passcode-en")
    }

    func testDictationFlowInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        let record = app.buttons["dictation.record"]
        XCTAssertTrue(record.waitForExistence(timeout: 30))
        XCTAssertEqual(record.label, "Aufnehmen")
        attach(app, name: "dictation-de")

        record.tap()
        let stop = app.buttons["dictation.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()

        let transcript = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Testperson")).firstMatch
        XCTAssertTrue(transcript.waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["rating.discard"].exists)
        assertMarksShareOneRow(in: app)
        attach(app, name: "rating-de")
        markFields(in: app)

        let finish = app.buttons["rating.finish"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        waitUntilEnabled(finish)
        finish.tap()

        let row = trialRow(in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["trial.export"].firstMatch.waitForExistence(timeout: 5))
        let delete = revealDelete(on: row, in: app)
        attach(app, name: "trials-de")
        delete.tap()
        XCTAssertFalse(row.waitForExistence(timeout: 2))
    }

    func testDictationFlowInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        let record = app.buttons["dictation.record"]
        XCTAssertTrue(record.waitForExistence(timeout: 30))
        XCTAssertEqual(record.label, "Record")
        attach(app, name: "dictation-en")

        record.tap()
        let stop = app.buttons["dictation.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()

        let transcript = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Testperson")).firstMatch
        XCTAssertTrue(transcript.waitForExistence(timeout: 10))
        assertMarksShareOneRow(in: app)
        attach(app, name: "rating-en")
        markFields(in: app)

        let finish = app.buttons["rating.finish"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        waitUntilEnabled(finish)
        finish.tap()

        let row = trialRow(in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["trial.export"].firstMatch.waitForExistence(timeout: 5))
        let delete = revealDelete(on: row, in: app)
        attach(app, name: "trials-en")
        delete.tap()
        XCTAssertFalse(row.waitForExistence(timeout: 2))
    }

    func testTestSetFlowInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        openSentenceOne(in: app, listShot: "testset-list-de", recordShot: "testset-record-de")
        let status = app.descendants(matching: .any)["testset.extractionStatus"].firstMatch
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        XCTAssertTrue(status.label.contains("ok"))
        XCTAssertTrue(app.staticTexts["testset.soll.chiefComplaint"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["testset.ist.chiefComplaint"].exists)
        XCTAssertTrue(app.staticTexts["testset.match.chiefComplaint"].exists)
        attach(app, name: "testset-result-de")
    }

    func testTestSetFlowInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        openSentenceOne(in: app, listShot: "testset-list-en", recordShot: "testset-record-en")
        let status = app.descendants(matching: .any)["testset.extractionStatus"].firstMatch
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        XCTAssertTrue(status.label.contains("ok"))
        XCTAssertTrue(app.staticTexts["testset.soll.chiefComplaint"].waitForExistence(timeout: 5))
        attach(app, name: "testset-result-en")
    }

    func testDistributionInternalShowsToolsInGerman() {
        let app = launch(language: "de", locale: "de_DE")
        let spike = app.buttons["spike.open"]
        XCTAssertTrue(spike.waitForExistence(timeout: 30))
        XCTAssertTrue(app.buttons["testset.open"].exists)
        attach(app, name: "tools-dictation-de")
        spike.tap()
        let toggle = app.descendants(matching: .any)["spike.usePrevious"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        attach(app, name: "tools-spike-de")
    }

    func testDistributionInternalShowsToolsInEnglish() {
        let app = launch(language: "en", locale: "en_US")
        let spike = app.buttons["spike.open"]
        XCTAssertTrue(spike.waitForExistence(timeout: 30))
        XCTAssertTrue(app.buttons["testset.open"].exists)
        attach(app, name: "tools-dictation-en")
        spike.tap()
        let toggle = app.descendants(matching: .any)["spike.usePrevious"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        attach(app, name: "tools-spike-en")
    }

    func testDistributionHiddenHidesTools() {
        let app = launch(language: "de", locale: "de_DE", distribution: "hidden")
        XCTAssertTrue(app.buttons["dictation.record"].waitForExistence(timeout: 30))
        XCTAssertFalse(app.buttons["spike.open"].exists)
        XCTAssertFalse(app.buttons["testset.open"].exists)
    }

    func testPresentedToolsExportIsHittable() {
        let app = launch(language: "de", locale: "de_DE", dictationRoot: false, orientation: .landscapeLeft)
        let open = app.buttons["practice.openDictation"]
        XCTAssertTrue(open.waitForExistence(timeout: 30))

        XCUIDevice.shared.orientation = .landscapeLeft
        waitForOrientation(wide: true, in: app)
        open.tap()
        runSpike(in: app, shot: "tools-presented-spike-landscape-de")
        assertExportsHittable(in: app, name: "landscape")
        let landscapeClose = app.buttons["practice.closeDictation"]
        assertFullyVisible(landscapeClose, name: "practice.closeDictation landscape", in: app)
        landscapeClose.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.descendants(matching: .any)["patient.list"].firstMatch.waitForExistence(timeout: 5))

        XCUIDevice.shared.orientation = .portrait
        waitForOrientation(wide: false, in: app)
        let openAgain = app.buttons["practice.openDictation"]
        let ready = NSPredicate(format: "isHittable == true")
        XCTAssertEqual(
            XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: ready, object: openAgain)], timeout: 10),
            .completed
        )
        openAgain.tap()
        runSpike(in: app, shot: "tools-presented-spike-de")
        assertExportsHittable(in: app, name: "portrait")
        let back = app.buttons["spike.back"]
        assertFullyVisible(back, name: "spike.back", in: app)
        back.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.buttons["spike.open"].waitForExistence(timeout: 5))
        attach(app, name: "tools-presented-trial-de")
        let close = app.buttons["practice.closeDictation"]
        assertHittable(close, name: "practice.closeDictation", in: app)
        close.tap()
        XCTAssertTrue(app.descendants(matching: .any)["patient.list"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["spike.run"].exists)
    }

    private func runSpike(in app: XCUIApplication, shot: String) {
        let trialExport = app.descendants(matching: .any)["trial.export"].firstMatch
        if !trialExport.waitForExistence(timeout: 8) {
            let showSidebar = app.buttons["Seitenleiste einblenden"]
            if showSidebar.exists {
                showSidebar.tap()
            }
        }
        XCTAssertTrue(trialExport.waitForExistence(timeout: 10))
        let spike = app.buttons["spike.open"]
        XCTAssertTrue(spike.waitForExistence(timeout: 5))
        spike.tap()
        let run = app.buttons["spike.run"]
        XCTAssertTrue(run.waitForExistence(timeout: 5))
        run.tap()
        XCTAssertTrue(app.descendants(matching: .any)["spike.summary"].firstMatch.waitForExistence(timeout: 15))
        XCTAssertTrue(app.descendants(matching: .any)["spike.export"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["spike.back"].waitForExistence(timeout: 5))
        attach(app, name: shot)
    }

    private func assertExportsHittable(in app: XCUIApplication, name: String) {
        assertHittable(app.descendants(matching: .any)["trial.export"].firstMatch, name: "trial.export \(name)", in: app)
        assertHittable(app.descendants(matching: .any)["spike.export"].firstMatch, name: "spike.export \(name)", in: app)
        assertFullyVisible(app.buttons["spike.back"], name: "spike.back \(name)", in: app)
    }

    private func waitForOrientation(wide: Bool, in app: XCUIApplication) {
        let deadline = Date().addingTimeInterval(15)
        var frame = CGRect.zero
        while Date() < deadline {
            frame = app.windows.firstMatch.frame
            if (frame.width > frame.height) == wide { return }
            RunLoop.current.run(until: Date().addingTimeInterval(0.25))
        }
        XCTFail("window \(frame)")
    }

    func testExtractionSpikeMLXInGerman() {
        let app = launch(language: "de", locale: "de_DE", extra: ["-uiTestMLXSpike"])
        let open = app.buttons["spike.open"]
        XCTAssertTrue(open.waitForExistence(timeout: 30))
        open.tap()
        XCTAssertTrue(app.descendants(matching: .any)["spike.mlx.simulator"].firstMatch.waitForExistence(timeout: 5))
        let qwenProgress = app.descendants(matching: .any)["spike.mlx.C-qwen3-4b.progress"].firstMatch
        XCTAssertTrue(qwenProgress.waitForExistence(timeout: 5))
        XCTAssertTrue(qwenProgress.label.contains("%"))
        XCTAssertTrue(qwenProgress.label.contains("/"))
        let ministralProgress = app.descendants(matching: .any)["spike.mlx.C-ministral-3b.progress"].firstMatch
        XCTAssertTrue(ministralProgress.waitForExistence(timeout: 5))
        XCTAssertTrue(ministralProgress.label.contains("%"))
        attach(app, name: "spike-mlx-download-de")
        app.buttons["spike.run"].tap()
        let summary = app.descendants(matching: .any)["spike.summary"].firstMatch
        XCTAssertTrue(summary.waitForExistence(timeout: 20))
        XCTAssertTrue(summary.label.contains("current"))
        XCTAssertTrue(summary.label.contains("improved"))
        XCTAssertTrue(summary.label.contains("C-qwen3-4b"))
        XCTAssertTrue(summary.label.contains("C-ministral-3b"))
        XCTAssertTrue(summary.label.contains("/70"))
        XCTAssertTrue(summary.label.contains("/55"))
        XCTAssertTrue(summary.label.contains("/125"))
        XCTAssertTrue(summary.label.contains("Mittlere Latenz"))
        XCTAssertTrue(summary.label.contains("p95-Latenz"))
        XCTAssertTrue(summary.label.contains("Spitzenspeicher"))
        XCTAssertTrue(summary.label.contains("Ladezeit"))
        XCTAssertTrue(app.descendants(matching: .any)["spike.export"].firstMatch.exists)
        attach(app, name: "spike-mlx-summary-de")
    }

    func testExtractionSpikeInGerman() {
        openSpike(
            language: "de",
            locale: "de_DE",
            summary: "spike-summary-de",
            overlong: "spike-overlong-de",
            overlongLabel: "zu lang"
        )
    }

    func testExtractionSpikeInEnglish() {
        openSpike(
            language: "en",
            locale: "en_US",
            summary: "spike-summary-en",
            overlong: "spike-overlong-en",
            overlongLabel: "overlong"
        )
    }

    func testUnavailableModelInGerman() {
        let app = launch(language: "de", locale: "de_DE", extra: ["-uiTestUnavailable"])
        let intelligence = app.staticTexts["availability.appleIntelligence"]
        XCTAssertTrue(intelligence.waitForExistence(timeout: 30))
        XCTAssertTrue(intelligence.label.contains("Apple Intelligence"))
        XCTAssertTrue(app.staticTexts["availability.speechAsset"].exists)
        XCTAssertTrue(app.buttons["availability.download"].exists)
        XCTAssertFalse(app.buttons["dictation.record"].exists)
        attach(app, name: "unavailable-de")
    }

    func testUnavailableModelInEnglish() {
        let app = launch(language: "en", locale: "en_US", extra: ["-uiTestUnavailable"])
        let intelligence = app.staticTexts["availability.appleIntelligence"]
        XCTAssertTrue(intelligence.waitForExistence(timeout: 30))
        XCTAssertEqual(intelligence.label, "Apple Intelligence is turned off.")
        XCTAssertTrue(app.staticTexts["availability.speechAsset"].exists)
        attach(app, name: "unavailable-en")
    }

    func testStoreOpenFailureInGerman() {
        let app = launch(language: "de", locale: "de_DE", fixtures: false, unlocked: false, extra: ["-uiTestStoreFailure"])
        let title = app.staticTexts["store.error.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(title.label, "Die lokale Datenbank konnte nicht geöffnet werden.")
        XCTAssertTrue(app.staticTexts["store.error.code"].exists)
        attach(app, name: "store-error-de")
    }

    func testStoreOpenFailureInEnglish() {
        let app = launch(language: "en", locale: "en_US", fixtures: false, unlocked: false, extra: ["-uiTestStoreFailure"])
        let title = app.staticTexts["store.error.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30))
        XCTAssertEqual(title.label, "The local database could not be opened.")
        attach(app, name: "store-error-en")
    }

    private func openSpike(
        language: String,
        locale: String,
        summary: String,
        overlong: String,
        overlongLabel: String
    ) {
        let app = launch(language: language, locale: locale)
        let open = app.buttons["spike.open"]
        XCTAssertTrue(open.waitForExistence(timeout: 30))
        open.tap()
        let availability = app.staticTexts["spike.availability"]
        XCTAssertTrue(availability.waitForExistence(timeout: 5))
        XCTAssertTrue(availability.label.contains("available"))
        XCTAssertTrue(app.descendants(matching: .any)["spike.usePrevious"].firstMatch.exists)
        app.buttons["spike.run"].tap()
        let summaryElement = app.descendants(matching: .any)["spike.summary"].firstMatch
        XCTAssertTrue(summaryElement.waitForExistence(timeout: 10))
        XCTAssertTrue(summaryElement.label.contains("current"))
        XCTAssertTrue(summaryElement.label.contains("improved"))
        XCTAssertTrue(summaryElement.label.contains(language == "de" ? "Bestanden" : "Passed"))
        XCTAssertTrue(summaryElement.label.contains(language == "de" ? "Bisheriger Satz" : "Baseline set"))
        XCTAssertTrue(summaryElement.label.contains(language == "de" ? "Neuer Satz" : "New set"))
        XCTAssertTrue(summaryElement.label.contains(language == "de" ? "Gesamt" : "Total"))
        XCTAssertTrue(summaryElement.label.contains("/70"))
        XCTAssertTrue(summaryElement.label.contains("/55"))
        XCTAssertTrue(summaryElement.label.contains("/125"))
        XCTAssertTrue(app.descendants(matching: .any)["spike.export"].firstMatch.exists)
        attach(app, name: summary)
        let character = app.descendants(matching: .any)["spike.match.01.improved.character"].firstMatch
        reveal(character, in: app)
        XCTAssertTrue(character.label.contains(language == "de" ? "Treffer" : "Match"))
        attach(app, name: language == "de" ? "spike-character-de" : "spike-character-en")
        let row = app.descendants(matching: .any)["spike.match.02.current.chiefComplaint"].firstMatch
        reveal(row, in: app)
        XCTAssertTrue(row.label.contains(overlongLabel))
        XCTAssertTrue(app.staticTexts["Soll"].exists || app.staticTexts["Expected"].exists)
        attach(app, name: overlong)
    }

    private func openSentenceOne(in app: XCUIApplication, listShot: String, recordShot: String) {
        let open = app.buttons["testset.open"]
        XCTAssertTrue(open.waitForExistence(timeout: 30))
        open.tap()
        let sentence = app.buttons["testset.sentence.01"]
        XCTAssertTrue(sentence.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["testset.list"].firstMatch.exists)
        attach(app, name: listShot)
        if listShot == "testset-list-de" {
            let list = app.descendants(matching: .any)["testset.list"].firstMatch
            let practice = app.buttons["testset.sentence.13"]
            var swipes = 0
            while !practice.exists && swipes < 12 {
                list.swipeUp()
                swipes += 1
            }
            XCTAssertTrue(practice.waitForExistence(timeout: 2))
            XCTAssertTrue(practice.label.contains("Linde"))
            XCTAssertTrue(practice.label.contains("Neuer Satz"))
            attach(app, name: "testset-practice-de")
        }
        let first = app.buttons["testset.sentence.01"]
        if !first.isHittable {
            var swipes = 0
            while !first.isHittable && swipes < 8 {
                app.swipeDown()
                swipes += 1
            }
        }
        first.tap()
        let prompt = app.staticTexts["testset.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 5))
        XCTAssertTrue(prompt.label.contains("Nackenschmerzen"))
        let record = app.buttons["dictation.record"]
        XCTAssertTrue(record.waitForExistence(timeout: 5))
        attach(app, name: recordShot)
        record.tap()
        let stop = app.buttons["dictation.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()
    }

    private func trialRow(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "trial.row").firstMatch
    }

    private func revealDelete(on row: XCUIElement, in app: XCUIApplication) -> XCUIElement {
        let button = app.buttons.matching(identifier: "trial.delete").firstMatch
        let start = row.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5))
        let end = row.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5))
        for _ in 0..<3 {
            start.press(forDuration: 0.05, thenDragTo: end)
            if button.waitForExistence(timeout: 2) {
                return button
            }
        }
        XCTAssertTrue(button.waitForExistence(timeout: 2))
        return button
    }

    private func assertMarksShareOneRow(in app: XCUIApplication) {
        let right = app.buttons["rating.chiefComplaint.right"]
        let wrong = app.buttons["rating.chiefComplaint.wrong"]
        let missing = app.buttons["rating.chiefComplaint.missing"]
        XCTAssertTrue(right.waitForExistence(timeout: 5))
        XCTAssertTrue(wrong.exists)
        XCTAssertTrue(missing.exists)
        XCTAssertEqual(right.frame.minY, wrong.frame.minY, accuracy: 2)
        XCTAssertEqual(wrong.frame.minY, missing.frame.minY, accuracy: 2)
    }

    private func markFields(in app: XCUIApplication) {
        for field in fields {
            let mark = field == "painIntensity" ? "wrong" : "right"
            let button = app.buttons["rating.\(field).\(mark)"]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            if !button.isHittable {
                app.scrollViews["rating.fields.scroll"].swipeUp()
            }
            button.tap()
        }
        let correction = app.textFields["rating.painIntensity.correction"]
        XCTAssertTrue(correction.waitForExistence(timeout: 5))
        correction.tap()
        correction.typeText("5")
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        for _ in 0..<24 {
            if element.exists {
                let frame = element.frame
                let bounds = window.frame
                if frame.height > 0, frame.minY >= bounds.minY + 80, frame.maxY <= bounds.maxY - 24 {
                    return
                }
            }
            start.press(forDuration: 0.02, thenDragTo: end)
        }
        XCTAssertTrue(element.waitForExistence(timeout: 2))
    }

    private func waitUntilEnabled(_ element: XCUIElement) {
        let enabled = NSPredicate(format: "isEnabled == true")
        let expectation = XCTNSPredicateExpectation(predicate: enabled, object: element)
        wait(for: [expectation], timeout: 5)
    }

    private func assertHittable(_ element: XCUIElement, name: String, in app: XCUIApplication) {
        assertFullyVisible(element, name: name, in: app)
        let hittable = NSPredicate(format: "isHittable == true")
        let expectation = XCTNSPredicateExpectation(predicate: hittable, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: 3)
        XCTAssertEqual(result, .completed, "\(name) frame \(element.frame)")
    }

    private func assertFullyVisible(_ element: XCUIElement, name: String, in app: XCUIApplication) {
        XCTAssertTrue(element.waitForExistence(timeout: 5), name)
        let window = app.windows.firstMatch.frame
        let frame = element.frame
        XCTAssertGreaterThan(frame.width, 10, name)
        XCTAssertGreaterThan(frame.height, 10, name)
        XCTAssertGreaterThanOrEqual(frame.minX, window.minX - 1, name)
        XCTAssertGreaterThanOrEqual(frame.minY, window.minY - 1, name)
        XCTAssertLessThanOrEqual(frame.maxX, window.maxX + 1, name)
        XCTAssertLessThanOrEqual(frame.maxY, window.maxY + 1, name)
        let close = app.buttons["practice.closeDictation"]
        if close.exists, element.identifier != close.identifier {
            XCTAssertFalse(frame.intersects(close.frame), "\(name) \(frame) overlaps close \(close.frame)")
        }
    }

    private func launch(
        language: String,
        locale: String,
        fixtures: Bool = true,
        unlocked: Bool = true,
        distribution: String = "internal",
        dictationRoot: Bool = true,
        orientation: UIDeviceOrientation = .portrait,
        extra: [String] = []
    ) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-AppleLanguages",
            "(\(language))",
            "-AppleLocale",
            locale,
            "-uiTestDistribution",
            distribution
        ]
        if fixtures {
            arguments.append("-uiTestFixtures")
        }
        if unlocked {
            arguments.append("-uiTestUnlocked")
        }
        if dictationRoot {
            arguments.append("-uiTestDictationRoot")
        }
        arguments.append(contentsOf: extra)
        app.launchArguments = arguments
        XCUIDevice.shared.orientation = orientation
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
