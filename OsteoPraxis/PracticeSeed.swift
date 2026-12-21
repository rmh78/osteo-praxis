import Foundation
import SwiftData

enum PracticeSeed {
    static let argument = "-uiTestPatientSeed"

    @MainActor
    static func installIfRequested(in context: ModelContext) throws {
        #if SAMPLE_PATIENT
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains(argument) else { return }
        #endif
        try installSample(in: context)
        #endif
    }

    #if SAMPLE_PATIENT
    @MainActor
    static func installSample(in context: ModelContext) throws {
        let existing = try context.fetchCount(FetchDescriptor<Patient>())
        guard existing == 0 else { return }

        let ada = Patient(
            name: "Ada Beispiel",
            dateOfBirth: date(1984, 3, 12),
            contactNote: "Nur Testdaten, keine echte Person",
            gender: .female,
            now: date(2026, 1, 1)
        )
        let theo = Patient(
            name: "Theo Müller",
            dateOfBirth: date(1979, 11, 2),
            contactNote: "",
            gender: .male,
            now: date(2026, 1, 2)
        )
        context.insert(ada)
        context.insert(theo)

        let first = AppointmentFactory.make(
            for: ada,
            startsAt: date(2026, 2, 1, 9, 0),
            status: .completed,
            now: date(2026, 2, 1)
        )
        first.chiefComplaint = "Stechende Nackenschmerzen links"
        first.sinceWhen = "seit fünf Tagen"
        first.painText = "7"
        first.character = "stechend"
        first.hypothesis = "Testthese Nacken, von der Therapeutin formuliert"
        first.treatmentNote = "Testbehandlung an der Halswirbelsäule"
        first.changeAssessmentRaw = SessionChange.better.rawValue
        first.examinationNote = "Allgemeine Untersuchung ohne besonderen Befund"
        first.mainSymptom = "Nacken links"
        first.safetyJSON = SafetyChecklist.json(answeredNo(SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)))
        context.insert(first)

        let followUp = AppointmentFactory.make(
            for: ada,
            startsAt: date(2026, 3, 1, 10, 0),
            status: .inProgress,
            now: date(2026, 3, 1)
        )
        followUp.isFollowUp = true
        followUp.priorAnamnesisJSON = AnamnesisSnapshot(appointment: first).json()
        followUp.safetyJSON = SafetyChecklist.json(
            SafetyChecklist.snapshot(definitions: SafetyChecklist.defaults)
        )
        context.insert(followUp)
        try context.save()
    }

    private static func answeredNo(_ record: SafetyRecord) -> SafetyRecord {
        record.items.reduce(record) { current, item in
            SafetyChecklist.answer(current, key: item.key, state: .no)
        }
    }

    private static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        let components = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)
        return calendar.date(from: components) ?? Date(timeIntervalSince1970: 0)
    }
    #endif
}
