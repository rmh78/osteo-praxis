import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

struct SafetyChecklistTests {
    @Test func defaultsIncludeTheNamedItemsAndPainkillerExplanation() {
        let defaults = SafetyChecklist.defaults
        #expect(defaults.count == 12)
        #expect(defaults.allSatisfy { $0.isActive })
        let keys = defaults.map(\.key)
        #expect(keys.contains("painkillerUse"))
        #expect(keys.contains("systemicDisease"))
        #expect(keys.contains("tumourHistory"))
        #expect(keys.contains("immediateLoadPain"))
        let painkiller = defaults.first { $0.key == "painkillerUse" }
        #expect(painkiller?.explanationDE == "verfälscht die Schmerzangabe")
        #expect(painkiller?.explanationEN == "may mask pain reports")
        #expect(painkiller?.textDE == "Schmerzmittel-Einnahme")
        #expect(painkiller?.textEN == "Painkiller use")
    }

    @Test func aNewSnapshotIsUnansweredAndAllNoOrNotAssessedIsComplete() {
        let unanswered = SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        #expect(unanswered.snapshotted)
        #expect(unanswered.items.count == 12)
        #expect(unanswered.items.allSatisfy { $0.state == nil })
        #expect(unanswered.decision == nil)
        #expect(unanswered.rationale.isEmpty)
        #expect(unanswered.confirmation == nil)
        #expect(!SafetyChecklist.isComplete(unanswered))
        #expect(!SafetyChecklist.showsHint(unanswered))
        #expect(SafetyChecklist.remainingCount(unanswered) == 12)

        let allNo = answerAll(unanswered, .no)
        #expect(SafetyChecklist.isComplete(allNo))
        #expect(!SafetyChecklist.showsHint(allNo))
        #expect(SafetyChecklist.remainingCount(allNo) == 0)
        #expect(allNo.decision == nil)

        let allNotAssessed = answerAll(unanswered, .notAssessed)
        #expect(SafetyChecklist.isComplete(allNotAssessed))
        #expect(!SafetyChecklist.showsHint(allNotAssessed))
    }

    @Test func yesStaysIncompleteUntilDecisionAndNonEmptyRationale() {
        var record = SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        record = SafetyChecklist.answer(record, key: "nightPain", state: .yes)
        #expect(SafetyChecklist.showsHint(record))
        #expect(!SafetyChecklist.isComplete(record))
        #expect(SafetyChecklist.remainingCount(record) == 12)

        record = answerAllExcept(record, key: "nightPain", state: .no)
        #expect(!SafetyChecklist.isComplete(record))
        #expect(SafetyChecklist.remainingCount(record) == 1)

        record = SafetyChecklist.setDecision(record, .treat)
        #expect(!SafetyChecklist.isComplete(record))
        #expect(SafetyChecklist.remainingCount(record) == 1)

        record = SafetyChecklist.setRationale(record, "   ")
        #expect(!SafetyChecklist.isComplete(record))

        record = SafetyChecklist.setRationale(record, "Abklärung mit der Ärztin besprochen")
        #expect(SafetyChecklist.isComplete(record))
        #expect(SafetyChecklist.remainingCount(record) == 0)
        #expect(SafetyChecklist.showsHint(record))
    }

    @Test func anEmptyActiveCatalogSnapshotsToComplete() {
        let record = SafetyChecklist.snapshot(definitions: [])
        #expect(record.snapshotted)
        #expect(record.items.isEmpty)
        #expect(SafetyChecklist.isComplete(record))
        #expect(SafetyChecklist.remainingCount(record) == 0)
    }

    @Test func aSnapshotKeepsOldTextWhenTheCatalogChanges() {
        var definitions = SafetyChecklist.defaults
        var record = SafetyChecklist.snapshot(definitions: definitions)
        record = SafetyChecklist.answer(record, key: "nightPain", state: .no)
        let originalNight = record.items.first { $0.key == "nightPain" }?.textDE

        if let index = definitions.firstIndex(where: { $0.key == "nightPain" }) {
            definitions[index].textDE = "Geänderter Nachtschmerz"
        }
        let custom = SafetyItemDefinition(
            key: "custom.region",
            textDE: "Regionales Zeichen",
            textEN: "Regional sign",
            explanationDE: "",
            explanationEN: "",
            isActive: true
        )
        definitions.append(custom)
        definitions.removeAll { $0.key == "paresthesia" }

        let kept = SafetyChecklist.ensureSnapshot(record, definitions: definitions)
        #expect(kept.items.first { $0.key == "nightPain" }?.textDE == originalNight)
        #expect(kept.items.first { $0.key == "nightPain" }?.state == .no)
        #expect(!kept.items.contains { $0.key == "custom.region" })
        #expect(kept.items.contains { $0.key == "paresthesia" })

        let fresh = SafetyChecklist.snapshot(definitions: definitions)
        #expect(fresh.items.first { $0.key == "nightPain" }?.textDE == "Geänderter Nachtschmerz")
        #expect(fresh.items.contains { $0.key == "custom.region" })
        #expect(!fresh.items.contains { $0.key == "paresthesia" })
        #expect(fresh.items.allSatisfy { $0.state == nil })
    }

    @Test func dictationDoesNotTickOrProposeASafetyItem() {
        let record = SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        var fields = ExtractedAnamnesis()
        fields.aggravatingFactors = "nachts schlimmer"
        let outcome = ExtractionOutcome(
            fields: fields,
            proposals: [
                .aggravatingFactors: FieldProposal(
                    proposedValue: "nachts schlimmer",
                    proposedQuote: "nachts schlimmer",
                    dropped: false
                )
            ],
            droppedCount: 0
        )
        let next = SafetyChecklist.unchangedByDictation(
            transcript: "nachts schlimmer",
            outcome: outcome,
            record: record
        )
        #expect(next == record)
        #expect(next.items.allSatisfy { $0.state == nil })
        #expect(!SafetyChecklist.showsHint(next))
    }

    @Test func confirmUnchangedUnlocksFromACompletePriorAndALaterAnswerLocksAgain() {
        let priorID = UUID()
        let at = Date(timeIntervalSince1970: 1_700_000_000)
        let prior = answerAll(SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults), .no)
        let current = SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        #expect(!SafetyChecklist.isComplete(current))

        let confirmed = SafetyChecklist.confirmUnchanged(
            current,
            prior: prior,
            priorAppointmentID: priorID,
            at: at
        )
        #expect(SafetyChecklist.isComplete(confirmed))
        #expect(SafetyChecklist.remainingCount(confirmed) == 0)
        #expect(confirmed.confirmation?.priorAppointmentID == priorID)
        #expect(confirmed.confirmation?.confirmedAt == at)
        #expect(confirmed.confirmation?.items == prior.items)
        #expect(confirmed.items.allSatisfy { $0.state == nil })

        let incompletePrior = SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        let ignored = SafetyChecklist.confirmUnchanged(
            current,
            prior: incompletePrior,
            priorAppointmentID: priorID,
            at: at
        )
        #expect(ignored == current)
        #expect(ignored.confirmation == nil)

        let afterAnswer = SafetyChecklist.answer(confirmed, key: "nightPain", state: .no)
        #expect(afterAnswer.confirmation == nil)
        #expect(!SafetyChecklist.isComplete(afterAnswer))
        #expect(SafetyChecklist.remainingCount(afterAnswer) == 11)
    }

    @Test func invalidJSONParsesToAnUnsnapshottedRecord() {
        #expect(SafetyChecklist.record(from: "") == .empty)
        #expect(SafetyChecklist.record(from: "   ") == .empty)
        let invalid = SafetyChecklist.record(from: "{")
        #expect(!invalid.snapshotted)
        #expect(invalid.items.isEmpty)
        #expect(invalid.confirmation == nil)
        #expect(!SafetyChecklist.isComplete(invalid))
    }

    @Test func jsonRoundTripsACompleteRecord() {
        var record = answerAll(SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults), .no)
        record = SafetyChecklist.answer(record, key: "nightPain", state: .yes)
        record = SafetyChecklist.setDecision(record, .refer)
        record = SafetyChecklist.setRationale(record, "Überweisung")
        let loaded = SafetyChecklist.record(from: SafetyChecklist.json(record))
        #expect(loaded == record)
        #expect(SafetyChecklist.isComplete(loaded))
    }

    @Test func englishLocaleSelectsEnglishItemText() {
        let item = SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults).items
            .first { $0.key == "painkillerUse" }
        #expect(item?.text(for: Locale(identifier: "de_DE")) == "Schmerzmittel-Einnahme")
        #expect(item?.text(for: Locale(identifier: "en_US")) == "Painkiller use")
        #expect(item?.explanation(for: Locale(identifier: "de_DE")) == "verfälscht die Schmerzangabe")
        #expect(item?.explanation(for: Locale(identifier: "en_US")) == "may mask pain reports")
    }

    @Test func prefillDoesNotChangeSafetyJSON() {
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        let appointment = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .inProgress
        )
        #expect(appointment.safetyJSON.isEmpty)
        #expect(SafetyChecklist.record(from: appointment.safetyJSON).confirmation == nil)

        var fields = ExtractedAnamnesis()
        fields.aggravatingFactors = "nachts schlimmer"
        let outcome = ExtractionOutcome(fields: fields, proposals: [:], droppedCount: 0)
        let filled = AppointmentAnamnesis.prefill(
            transcript: "nachts schlimmer",
            outcome: outcome,
            into: AppointmentNote.load(from: appointment),
            followUp: false
        )
        filled.persist(to: appointment)
        #expect(appointment.safetyJSON.isEmpty)

        let previous = SafetyChecklist.json(
            answerAll(SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults), .no)
        )
        appointment.safetyJSON = previous
        let again = AppointmentAnamnesis.prefill(
            transcript: "nachts schlimmer",
            outcome: outcome,
            into: AppointmentNote.load(from: appointment),
            followUp: false
        )
        again.persist(to: appointment)
        #expect(appointment.safetyJSON == previous)
        #expect(SafetyChecklist.record(from: appointment.safetyJSON).items.allSatisfy { $0.state == .no })
    }

    @Test func factoryDoesNotSnapshotOrConfirm() {
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        let first = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .completed
        )
        let followUp = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 20),
            status: .inProgress
        )
        #expect(first.safetyJSON.isEmpty)
        #expect(followUp.safetyJSON.isEmpty)
        #expect(SafetyChecklist.record(from: followUp.safetyJSON).confirmation == nil)
        #expect(StoreSchemaMark.current == "c03")
    }
}

@MainActor
struct SafetyCatalogTests {
    @Test func loadSeedsDefaultsWhenTheKeyIsMissingAndSaveIsIsolated() {
        let suite = "safety.catalog.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        #expect(defaults.data(forKey: SafetyCatalog.key) == nil)
        #expect(defaults.object(forKey: "safety.unrelated") == nil)

        let loaded = SafetyCatalog.load(defaults)
        #expect(loaded.map(\.key) == SafetyChecklist.defaults.map(\.key))
        #expect(defaults.data(forKey: SafetyCatalog.key) != nil)

        var items = loaded
        items.append(
            SafetyItemDefinition(
                key: "custom.one",
                textDE: "Eigenes Zeichen",
                textEN: "Own sign",
                explanationDE: "",
                explanationEN: "",
                isActive: true
            )
        )
        SafetyCatalog.save(items, to: defaults)
        #expect(SafetyCatalog.load(defaults).contains { $0.key == "custom.one" })
        defaults.removePersistentDomain(forName: suite)
    }
}

@MainActor
struct SafetyStoreTests {
    @Test func safetyJSONPersistsOnTheAppointmentAndStaysC03() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        let patient = Patient(name: "Ada Beispiel", dateOfBirth: Date(timeIntervalSince1970: 0))
        context.insert(patient)
        let appointment = AppointmentFactory.make(
            for: patient,
            startsAt: Date(timeIntervalSince1970: 10),
            status: .inProgress
        )
        context.insert(appointment)
        #expect(appointment.safetyJSON.isEmpty)
        appointment.safetyJSON = SafetyChecklist.json(
            SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        )
        appointment.updatedAt = Date(timeIntervalSince1970: 11)
        try context.save()

        let stored = try context.fetch(FetchDescriptor<Appointment>())
        let row = try #require(stored.first)
        let loaded = SafetyChecklist.record(from: row.safetyJSON)
        #expect(loaded.snapshotted)
        #expect(loaded.items.count == 12)
        #expect(loaded.items.allSatisfy { $0.state == nil })
        #expect(StoreSchemaMark.current == "c03")
    }
}

private func answerAll(_ record: SafetyRecord, _ state: SafetyAnswerState) -> SafetyRecord {
    record.items.reduce(record) { current, item in
        SafetyChecklist.answer(current, key: item.key, state: state)
    }
}

private func answerAllExcept(
    _ record: SafetyRecord,
    key: String,
    state: SafetyAnswerState
) -> SafetyRecord {
    record.items.reduce(record) { current, item in
        guard item.key != key else { return current }
        return SafetyChecklist.answer(current, key: item.key, state: state)
    }
}
