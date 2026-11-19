import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

struct AppointmentNoteTests {
    @Test func prefillIntoEmptyFieldsMarksThemDictated() {
        let note = AppointmentAnamnesis.prefill(
            transcript: "  Die Testperson klagt.  ",
            outcome: keptOutcome(
                chiefComplaint: "Nackenschmerz",
                sinceWhen: "seit drei Wochen"
            ),
            into: .empty,
            followUp: false
        )
        #expect(note.transcripts == ["Die Testperson klagt."])
        #expect(note.fields.chiefComplaint == "Nackenschmerz")
        #expect(note.fields.sinceWhen == "seit drei Wochen")
        #expect(note.dictated == [.chiefComplaint, .sinceWhen])
        #expect(note.offers.isEmpty)
        #expect(note.updateSinceLast.isEmpty)
    }

    @Test func aNonEmptyFieldIsNotOverwrittenAndOfferAcceptWritesIt() {
        var note = AppointmentNote.empty
        note.fields.chiefComplaint = "Tippeingabe"
        note = AppointmentAnamnesis.prefill(
            transcript: "Diktat",
            outcome: keptOutcome(chiefComplaint: "Nackenschmerz", sinceWhen: "seit drei Wochen"),
            into: note,
            followUp: false
        )
        #expect(note.fields.chiefComplaint == "Tippeingabe")
        #expect(note.offers[.chiefComplaint] == "Nackenschmerz")
        #expect(!note.dictated.contains(.chiefComplaint))
        #expect(note.fields.sinceWhen == "seit drei Wochen")
        #expect(note.dictated.contains(.sinceWhen))

        let accepted = AppointmentAnamnesis.accept(field: .chiefComplaint, note: note)
        #expect(accepted.fields.chiefComplaint == "Nackenschmerz")
        #expect(accepted.offers[.chiefComplaint] == nil)
        #expect(accepted.dictated.contains(.chiefComplaint))

        let dismissed = AppointmentAnamnesis.dismiss(field: .chiefComplaint, note: note)
        #expect(dismissed.fields.chiefComplaint == "Tippeingabe")
        #expect(dismissed.offers[.chiefComplaint] == nil)
        #expect(!dismissed.dictated.contains(.chiefComplaint))
    }

    @Test func editAndConfirmClearTheDictatedMarker() {
        let filled = AppointmentAnamnesis.prefill(
            transcript: "Diktat",
            outcome: keptOutcome(chiefComplaint: "Nackenschmerz", sinceWhen: "seit drei Wochen"),
            into: .empty,
            followUp: false
        )
        let edited = AppointmentAnamnesis.edit(field: .chiefComplaint, to: "Korrigiert", note: filled)
        #expect(edited.fields.chiefComplaint == "Korrigiert")
        #expect(!edited.dictated.contains(.chiefComplaint))
        #expect(edited.offers[.chiefComplaint] == nil)
        #expect(edited.dictated.contains(.sinceWhen))

        let confirmed = AppointmentAnamnesis.confirm(field: .sinceWhen, note: filled)
        #expect(confirmed.fields.sinceWhen == "seit drei Wochen")
        #expect(!confirmed.dictated.contains(.sinceWhen))
        #expect(confirmed.dictated.contains(.chiefComplaint))
    }

    @Test func aSecondDictationAppendsATranscriptAndDoesNotReplaceANonEmptyField() {
        let first = AppointmentAnamnesis.prefill(
            transcript: "Erstes Diktat",
            outcome: keptOutcome(chiefComplaint: "Nackenschmerz"),
            into: .empty,
            followUp: false
        )
        let second = AppointmentAnamnesis.prefill(
            transcript: "Zweites Diktat",
            outcome: keptOutcome(chiefComplaint: "Kopfschmerz"),
            into: first,
            followUp: false
        )
        #expect(second.transcripts == ["Erstes Diktat", "Zweites Diktat"])
        #expect(second.fields.chiefComplaint == "Nackenschmerz")
        #expect(second.offers[.chiefComplaint] == "Kopfschmerz")
        #expect(second.dictated.contains(.chiefComplaint))
    }

    @Test func followUpRoutesTheTranscriptToUpdateSinceLastAndLeavesPriorJSONUntouched() {
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        let first = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .completed
        )
        first.chiefComplaint = "Nackenschmerz"
        first.priorAnamnesisJSON = "must-not-write"
        let followUp = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 20),
            status: .inProgress
        )
        let prior = followUp.priorAnamnesisJSON
        #expect(!prior.isEmpty)
        let note = AppointmentAnamnesis.prefill(
            transcript: "Seit gestern weniger Schmerz",
            outcome: keptOutcome(chiefComplaint: "Nackenschmerz"),
            into: AppointmentNote.load(from: followUp),
            followUp: true
        )
        #expect(note.updateSinceLast == "Seit gestern weniger Schmerz")
        #expect(note.updateDictated)
        #expect(note.updateOffer == nil)
        #expect(note.fields.chiefComplaint == "Nackenschmerz")
        note.persist(to: followUp)
        #expect(followUp.priorAnamnesisJSON == prior)
        #expect(followUp.updateSinceLast == "Seit gestern weniger Schmerz")

        let firstVisit = AppointmentAnamnesis.prefill(
            transcript: "Erstes Diktat",
            outcome: keptOutcome(chiefComplaint: "Nackenschmerz"),
            into: AppointmentNote.load(from: first),
            followUp: false
        )
        #expect(firstVisit.updateSinceLast.isEmpty)
        #expect(first.priorAnamnesisJSON == "must-not-write")
    }

    @Test func modelUnavailableAppendsTheTranscriptAndLeavesFieldsUnchanged() {
        var note = AppointmentNote.empty
        note.fields.chiefComplaint = "Tippeingabe"
        note.dictated = [.sinceWhen]
        note.offers[.trigger] = "Heben"
        note.updateSinceLast = "alt"
        note.updateOffer = "neu"
        let next = AppointmentAnamnesis.prefill(
            transcript: "Nur Transkript",
            outcome: nil,
            into: note,
            followUp: true
        )
        #expect(next.transcripts == ["Nur Transkript"])
        #expect(next.fields.chiefComplaint == "Tippeingabe")
        #expect(next.dictated == [.sinceWhen])
        #expect(next.offers[.trigger] == "Heben")
        #expect(next.updateSinceLast == "alt")
        #expect(next.updateOffer == "neu")
    }

    @Test func outOfRangePainTwelveOnAnEmptyFieldStaysVisibleAsNeedsCorrection() {
        let raw = RawAnamnesis(painIntensity: RawSlot(value: "12", quote: "zwölf von zehn"))
        let quoted = SchemaMapping.quoted(from: raw)
        let outcome = SpanGuard.apply(transcript: "Schmerz zwölf von zehn", quoted: quoted)
        let note = AppointmentAnamnesis.prefill(
            transcript: "Schmerz zwölf von zehn",
            outcome: outcome,
            into: .empty,
            followUp: false
        )
        #expect(note.fields.painText == "12")
        #expect(note.dictated.contains(.painIntensity))
        #expect(PainEntry(text: note.fields.painText) == .needsCorrection("12"))
        let applying = AppointmentAnamnesis.applying(outcome, to: AnamnesisFields())
        #expect(applying.painText == "12")
        var occupied = AnamnesisFields()
        occupied.painText = "7"
        #expect(AppointmentAnamnesis.applying(outcome, to: occupied).painText == "7")
    }

    @Test func archiveHidesThePatientAndShowArchivedListsOnlyArchived() {
        let ada = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        let theo = Patient(name: "Theo Müller", dateOfBirth: Date(timeIntervalSince1970: 1))
        let nora = Patient(name: "Nora Beispiel", dateOfBirth: Date(timeIntervalSince1970: 2))
        nora.archivedAt = Date(timeIntervalSince1970: 3)
        let patients = [theo, nora, ada]

        let visible = PatientListFilter.visible(patients: patients, query: "", showArchived: false)
        #expect(visible.map(\.name) == ["Ada Beispiel", "Theo Müller"])

        nora.archivedAt = nil
        ada.archivedAt = Date(timeIntervalSince1970: 4)
        let afterArchive = PatientListFilter.visible(patients: patients, query: "", showArchived: false)
        #expect(afterArchive.map(\.name) == ["Nora Beispiel", "Theo Müller"])

        ada.archivedAt = nil
        let restored = PatientListFilter.visible(patients: patients, query: "", showArchived: false)
        #expect(restored.map(\.name) == ["Ada Beispiel", "Nora Beispiel", "Theo Müller"])

        ada.archivedAt = Date(timeIntervalSince1970: 5)
        nora.archivedAt = Date(timeIntervalSince1970: 6)
        let archived = PatientListFilter.visible(patients: patients, query: "", showArchived: true)
        #expect(archived.map(\.name) == ["Ada Beispiel", "Nora Beispiel"])
        let searched = PatientListFilter.visible(patients: patients, query: "Ada", showArchived: true)
        #expect(searched.map(\.name) == ["Ada Beispiel"])
        let hiddenSearch = PatientListFilter.visible(patients: patients, query: "Ada", showArchived: false)
        #expect(hiddenSearch.isEmpty)
    }
}

@MainActor
struct AppointmentNoteStoreTests {
    @Test func appointmentCountMatchesTheAppointmentsThatCascadeDelete() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let first = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .completed
        )
        let second = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 20),
            status: .planned
        )
        context.insert(first)
        context.insert(second)
        try context.save()
        #expect(PatientDeletion.appointmentCount(patient) == 2)

        context.delete(patient)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Patient>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<Appointment>()).isEmpty)
    }

    @Test func noteColumnsRoundTripOnAppointment() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Theo Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let appointment = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .inProgress
        )
        context.insert(appointment)
        var note = AppointmentAnamnesis.prefill(
            transcript: "Diktat",
            outcome: keptOutcome(chiefComplaint: "Nackenschmerz"),
            into: .empty,
            followUp: false
        )
        note = AppointmentAnamnesis.edit(field: .sinceWhen, to: "getippt", note: note)
        note.offers[.trigger] = "Heben"
        note.persist(to: appointment)
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Appointment>())
        let loaded = AppointmentNote.load(from: stored[0])
        #expect(loaded.transcripts == ["Diktat"])
        #expect(loaded.fields.chiefComplaint == "Nackenschmerz")
        #expect(loaded.dictated == [.chiefComplaint])
        #expect(loaded.fields.sinceWhen == "getippt")
        #expect(loaded.offers[.trigger] == "Heben")
    }
}

private func keptOutcome(
    chiefComplaint: String? = nil,
    sinceWhen: String? = nil
) -> ExtractionOutcome {
    var fields = ExtractedAnamnesis()
    fields.chiefComplaint = chiefComplaint
    fields.sinceWhen = sinceWhen
    var proposals: [AnamnesisField: FieldProposal] = [:]
    if let chiefComplaint {
        proposals[.chiefComplaint] = FieldProposal(
            proposedValue: chiefComplaint,
            proposedQuote: chiefComplaint,
            dropped: false
        )
    }
    if let sinceWhen {
        proposals[.sinceWhen] = FieldProposal(
            proposedValue: sinceWhen,
            proposedQuote: sinceWhen,
            dropped: false
        )
    }
    return ExtractionOutcome(fields: fields, proposals: proposals, droppedCount: 0)
}
