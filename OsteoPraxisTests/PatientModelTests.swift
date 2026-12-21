import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

struct PatientModelTests {
    @Test func searchMatchesAFoldedPrefixAndAWord() {
        #expect(PatientSearch.matches(name: "Müller", query: "Mül"))
        #expect(PatientSearch.matches(name: "Müller", query: "muller"))
        #expect(PatientSearch.matches(name: "Ada Beispiel", query: "bei"))
        #expect(!PatientSearch.matches(name: "Ada Beispiel", query: "Zoe"))
        #expect(PatientSearch.matches(name: "Ada Beispiel", query: "  "))
    }

    @Test func painOutsideZeroToTenNeedsCorrection() {
        #expect(PainEntry(text: "") == .empty)
        #expect(PainEntry(text: " 7 ") == .valid(7))
        #expect(PainEntry(text: "0") == .valid(0))
        #expect(PainEntry(text: "10") == .valid(10))
        #expect(PainEntry(text: "12") == .needsCorrection("12"))
        #expect(PainEntry(text: "-1") == .needsCorrection("-1"))
        #expect(PainEntry(text: "sieben") == .needsCorrection("sieben"))
    }

    @Test func emptyHypothesisBlocksCompletionAndClearsACompletedStatus() {
        #expect(!AppointmentCompletion.canComplete(hypothesis: "  "))
        #expect(AppointmentCompletion.canComplete(hypothesis: "Eigene These"))
        #expect(
            AppointmentCompletion.statusAfterHypothesisEdit(hypothesis: "", status: .completed) == .inProgress
        )
        #expect(
            AppointmentCompletion.statusAfterHypothesisEdit(hypothesis: "These", status: .completed) == .completed
        )
    }

    @Test func followUpCopiesThePreviousAnamnesisAsReadOnlyText() {
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        let first = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .completed
        )
        first.chiefComplaint = "Nackenschmerz"
        first.painText = "7"
        first.hypothesis = "Testthese"
        let followUp = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 20),
            status: .inProgress
        )
        #expect(!first.isFollowUp)
        #expect(followUp.isFollowUp)
        #expect(followUp.chiefComplaint.isEmpty)
        #expect(followUp.updateSinceLast.isEmpty)
        let snapshot = AnamnesisSnapshot.decode(followUp.priorAnamnesisJSON)
        #expect(snapshot?.chiefComplaint == "Nackenschmerz")
        #expect(snapshot?.painText == "7")
        #expect(snapshot?.hypothesis == "Testthese")
    }

    @Test(arguments: [AppointmentStep.anamnesis, .visualFindings, .examination, .therapy])
    func eachStepHasAStableIdentifier(step: AppointmentStep) {
        #expect(step.accessibilityID.hasPrefix("appointment.step."))
    }
}

@MainActor
struct PatientStoreTests {
    @Test func createEditAndSearchPatients() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let created = Patient(
            name: "Ada Beispiel",
            dateOfBirth: Date(timeIntervalSince1970: 20),
            contactNote: "Nur Testdaten",
            now: Date(timeIntervalSince1970: 30)
        )
        context.insert(created)
        try context.save()

        created.name = "Ada Müller"
        created.contactNote = ""
        created.gender = .female
        created.updatedAt = Date(timeIntervalSince1970: 40)
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Patient>())
        #expect(stored.count == 1)
        #expect(stored.first?.name == "Ada Müller")
        #expect(stored.first?.gender == .female)
        #expect(stored.first?.contactNote.isEmpty == true)
        #expect(stored.first?.updatedAt == Date(timeIntervalSince1970: 40))
        let names = stored.map(\.name).filter { PatientSearch.matches(name: $0, query: "mül") }
        #expect(names == ["Ada Müller"])
    }

    @Test func createAppointmentNowAndWalkThePhases() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Theo Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let before = Date()
        let appointment = AppointmentFactory.make(for: patient, startsAt: Date(), status: .inProgress)
        context.insert(appointment)
        appointment.chiefComplaint = "Hauptbeschwerde"
        appointment.visualFindingsNote = "Sichtbefund als Text"
        appointment.examinationNote = "Untersuchung"
        appointment.mainSymptom = "Nacken"
        appointment.hypothesis = "Eigene These"
        appointment.treatmentNote = "Behandlung"
        appointment.changeAssessment = .better
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Appointment>())
        #expect(stored.count == 1)
        #expect(stored.first?.status == .inProgress)
        #expect(stored.first?.startsAt ?? .distantPast >= before)
        #expect(stored.first?.chiefComplaint == "Hauptbeschwerde")
        #expect(stored.first?.visualFindingsNote == "Sichtbefund als Text")
        #expect(stored.first?.hypothesis == "Eigene These")
        #expect(stored.first?.changeAssessment == .better)
        #expect(AppointmentCompletion.canComplete(hypothesis: stored.first?.hypothesis ?? ""))
    }

    @Test func plannedAppointmentStaysPlannedUntilOpened() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Theo Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let startsAt = Date(timeIntervalSince1970: 1_700_000_000)
        let appointment = AppointmentFactory.make(for: patient, startsAt: startsAt, status: .planned)
        context.insert(appointment)
        try context.save()
        let stored = try context.fetch(FetchDescriptor<Appointment>())
        #expect(stored.first?.status == .planned)
        #expect(stored.first?.startsAt == startsAt)
    }

    @Test func deletingAPatientDeletesAppointmentsAndDeletingAnAppointmentKeepsThePatient() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let first = AppointmentFactory.make(for: patient, startsAt: Date(timeIntervalSince1970: 10), status: .completed)
        let second = AppointmentFactory.make(for: patient, startsAt: Date(timeIntervalSince1970: 20), status: .planned)
        context.insert(first)
        context.insert(second)
        try context.save()

        context.delete(second)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Patient>()).count == 1)
        #expect(try context.fetch(FetchDescriptor<Appointment>()).count == 1)

        context.delete(patient)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Patient>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<Appointment>()).isEmpty)
    }

    @Test func unmarkedStoreIsRetiredAndAMarkedStoreStays() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("schema-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("OsteoPraxis.store")
        try Data("old-trial-store".utf8).write(to: url)
        let dropped = try StoreSchemaMark.prepare(storeURL: url)
        #expect(dropped == .droppedPreviousStore)
        #expect(!FileManager.default.fileExists(atPath: url.path))
        let contents = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        #expect(contents.contains { $0.lastPathComponent.hasPrefix(StoreSchemaMark.retiredPrefix) })
        #expect(try StoreSchemaMark.prepare(storeURL: url) == .ready)

        let container = try AppModelContainer.makeOnDisk(at: url)
        let context = ModelContext(container)
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 5))
        context.insert(patient)
        try context.save()
        let patientID = patient.patientID

        let reopened = try AppModelContainer.makeOnDisk(at: url)
        let stored = try ModelContext(reopened).fetch(FetchDescriptor<Patient>())
        #expect(stored.map(\.patientID) == [patientID])
        #expect(try ModelContext(reopened).fetch(FetchDescriptor<DictationTrial>()).isEmpty)
    }
}
