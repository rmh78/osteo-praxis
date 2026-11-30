import Foundation
import Testing
@testable import OsteoPraxis

struct GeneralExamTests {
    @Test func aNewExamHasTenEmptySystemsAndNoSelections() {
        let exam = GeneralExam.decode("")
        #expect(exam == GeneralExam.blank)
        #expect(exam.systems.map(\.system) == ExamSystem.allCases)
        #expect(exam.systems.allSatisfy { $0.state == .notAssessed && $0.quickTest.isEmpty && $0.note.isEmpty })
        #expect(!exam.inspectionReviewed)
        #expect(exam.leadingSystem == nil)
        #expect(exam.leadingNote.isEmpty)
        #expect(exam.tests.isEmpty)
        #expect(exam.spinal.isEmpty)
        #expect(exam.dysfunctions.isEmpty)
        #expect(exam.timeOrder.isEmpty)
        #expect(ExamProgress.isUntouched(exam, hypothesis: "  "))
        #expect(ExamProgress.mark(exam, hypothesis: "") == .empty)
    }

    @Test func brokenJSONDoesNotInventAnExam() {
        let exam = GeneralExam.decode("{")
        #expect(exam == GeneralExam.blank)
        #expect(exam.leadingSystem == nil)
    }

    @Test func aMissingSystemComesBackNotAssessed() {
        var partial = GeneralExam.blank
        partial.systems = [
            SystemExamEntry(system: .parietal, state: .finding, quickTest: "Federung", note: "hart")
        ]
        let stored = GeneralExam.encode(partial)
        let exam = GeneralExam.decode(stored)
        #expect(exam.systems.map(\.system) == ExamSystem.allCases)
        let parietal = exam.systems.first { $0.system == .parietal }
        #expect(parietal?.state == .finding)
        #expect(parietal?.quickTest == "Federung")
        let craniosacral = exam.systems.first { $0.system == .craniosacral }
        #expect(craniosacral?.state == .notAssessed)
        #expect(craniosacral?.quickTest.isEmpty == true)
    }

    @Test func openSystemsAreTheOnesWithoutAQuickTest() {
        var exam = GeneralExam.blank
        #expect(ExamProgress.openSystems(exam) == ExamSystem.allCases)
        exam.systems[1].quickTest = "  Federung "
        exam.systems[1].state = .finding
        let open = ExamProgress.openSystems(exam)
        #expect(!open.contains(.parietal))
        #expect(open.first == .craniosacral)
        #expect(open.count == 9)
        #expect(ExamProgress.mark(exam, hypothesis: "") == .inProgress)
    }

    @Test func aTestWithoutASideStaysIncomplete() {
        var exam = GeneralExam.blank
        exam.systems = exam.systems.map { entry in
            var next = entry
            next.quickTest = "kurz"
            return next
        }
        let open = ExamTestRow.empty()
        var closed = ExamTestRow.empty()
        closed.side = .right
        closed.result = .positive
        exam.tests = [open, closed]
        #expect(ExamProgress.incompleteTests(exam).map(\.id) == [open.id])
        #expect(ExamProgress.mark(exam, hypothesis: "Eigene These") == .inProgress)
        exam.tests = [closed]
        #expect(ExamProgress.incompleteTests(exam).isEmpty)
        #expect(ExamProgress.mark(exam, hypothesis: "Eigene These") == .done)
        #expect(ExamProgress.mark(exam, hypothesis: " ") == .inProgress)
    }

    @Test func spinalChipUsesShortSideTokens() {
        #expect(
            SpinalChipText.render(segment: " L4 ", motion: .frs, side: .right, languageCode: "de")
                == "L4 FRS re"
        )
        #expect(
            SpinalChipText.render(segment: "L4", motion: .frs, side: .right, languageCode: "en")
                == "L4 FRS R"
        )
        #expect(
            SpinalChipText.render(segment: "C1", motion: .nsr, side: .left, languageCode: "de")
                == "C1 NSR li"
        )
        #expect(
            SpinalChipText.render(segment: "C1", motion: .ers, side: .bilateral, languageCode: "en")
                == "C1 ERS B"
        )
        var exam = GeneralExam.blank
        let chip = SpinalNotation(id: UUID(), segment: "L4", motion: .frs, side: .right)
        exam.spinal = [chip]
        let stored = GeneralExam.decode(GeneralExam.encode(exam)).spinal.first
        #expect(stored?.segment == "L4")
        #expect(stored?.motion == .frs)
        #expect(stored?.side == .right)
    }

    @Test func finishGateFollowsTheHypothesisText() {
        let blocked = AppointmentCompletion.finish(hypothesis: "  ")
        #expect(!blocked.completes)
        #expect(blocked.showsMissingHypothesis)
        #expect(blocked.focusesHypothesis)
        let open = AppointmentCompletion.finish(hypothesis: "L4 hängt mit dem Nacken zusammen")
        #expect(open.completes)
        #expect(!open.showsMissingHypothesis)
        #expect(!open.focusesHypothesis)
    }

    @Test func patternSuggestionsStayInsideTheCatalog() {
        let patientText = "Friesische These aus einem anderen Termin"
        let matches = DysfunctionCatalog.suggestions(
            prefix: "FR",
            catalog: DysfunctionCatalog.patterns,
            custom: ["Diaphragm hold"]
        )
        #expect(matches == ["FRS"])
        #expect(!matches.contains(patientText))
        #expect(DysfunctionCatalog.suggestions(prefix: "FRS", catalog: DysfunctionCatalog.patterns, custom: []).isEmpty)
        #expect(DysfunctionCatalog.suggestions(prefix: "  ", catalog: DysfunctionCatalog.patterns, custom: ["FRS"]).isEmpty)
        #expect(
            DysfunctionCatalog.suggestions(prefix: "fr", catalog: DysfunctionCatalog.patterns, custom: [])
                == ["FRS"]
        )
    }

    @Test func customEntriesRoundTripWithoutReadingACase() {
        let suite = "GeneralExamTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let key = ExamCustomCatalog.patternsKey
        #expect(ExamCustomCatalog.entries(forKey: key, defaults: defaults).isEmpty)
        let stored = ExamCustomCatalog.add("  Hold  ", forKey: key, defaults: defaults)
        #expect(stored == ["Hold"])
        #expect(ExamCustomCatalog.add("hold", forKey: key, defaults: defaults) == ["Hold"])
        let matches = DysfunctionCatalog.suggestions(prefix: "ho", catalog: [], custom: stored)
        #expect(matches == ["Hold"])
    }
}
