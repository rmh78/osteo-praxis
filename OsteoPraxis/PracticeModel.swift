import Foundation
import SwiftData

enum PatientGender: String, Codable, CaseIterable, Identifiable, Sendable {
    case female
    case male
    case notSpecified

    var id: String { rawValue }

    var titleKey: String { "patient.gender.\(rawValue)" }

    var bodyFigure: InspectionBodyFigure {
        switch self {
        case .female, .notSpecified: .female
        case .male: .male
        }
    }
}

enum AppointmentStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case planned
    case inProgress
    case completed

    var id: String { rawValue }

    var titleKey: String { "appointment.status.\(rawValue)" }
}

enum SessionChange: String, Codable, CaseIterable, Identifiable, Sendable {
    case better
    case same
    case worse

    var id: String { rawValue }

    var titleKey: String { "appointment.change.\(rawValue)" }
}

enum AppointmentStep: Int, CaseIterable, Identifiable, Sendable {
    case anamnesis
    case visualFindings
    case examination
    case therapy

    var id: Int { rawValue }

    var titleKey: String {
        switch self {
        case .anamnesis: "appointment.step.anamnesis"
        case .visualFindings: "appointment.step.visual"
        case .examination: "appointment.step.examination"
        case .therapy: "appointment.step.therapy"
        }
    }

    var accessibilityID: String {
        switch self {
        case .anamnesis: "appointment.step.anamnesis"
        case .visualFindings: "appointment.step.visual"
        case .examination: "appointment.step.examination"
        case .therapy: "appointment.step.therapy"
        }
    }
}

enum PainEntry: Equatable, Sendable {
    case empty
    case valid(Int)
    case needsCorrection(String)

    init(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            self = .empty
            return
        }
        if let value = Int(trimmed), (0...10).contains(value) {
            self = .valid(value)
        } else {
            self = .needsCorrection(trimmed)
        }
    }
}

enum PatientSearch {
    static func matches(name: String, query: String, locale: Locale = Locale(identifier: "de_DE")) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return true }
        let foldedQuery = fold(trimmed, locale: locale)
        let foldedName = fold(name, locale: locale)
        if foldedName.hasPrefix(foldedQuery) { return true }
        return foldedName.split(separator: " ").contains { $0.hasPrefix(foldedQuery) }
    }

    static func fold(_ text: String, locale: Locale = Locale(identifier: "de_DE")) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: locale)
    }
}

enum AppointmentCompletion {
    struct FinishResult: Equatable, Sendable {
        var completes: Bool
        var showsMissingHypothesis: Bool
        var focusesHypothesis: Bool
    }

    static func canComplete(hypothesis: String) -> Bool {
        !hypothesis.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func finish(hypothesis: String) -> FinishResult {
        if canComplete(hypothesis: hypothesis) {
            return FinishResult(completes: true, showsMissingHypothesis: false, focusesHypothesis: false)
        }
        return FinishResult(completes: false, showsMissingHypothesis: true, focusesHypothesis: true)
    }

    static func statusAfterHypothesisEdit(hypothesis: String, status: AppointmentStatus) -> AppointmentStatus {
        if status == .completed, !canComplete(hypothesis: hypothesis) {
            return .inProgress
        }
        return status
    }
}

struct AnamnesisSnapshot: Codable, Equatable, Sendable {
    var chiefComplaint: String = ""
    var sinceWhen: String = ""
    var trigger: String = ""
    var localisation: String = ""
    var painText: String = ""
    var character: String = ""
    var aggravatingFactors: String = ""
    var relievingFactors: String = ""
    var anamnesisNote: String = ""
    var visualFindingsNote: String = ""
    var examinationNote: String = ""
    var mainSymptom: String = ""
    var updateSinceLast: String = ""
    var hypothesis: String = ""

    init() {}

    init(appointment: Appointment) {
        chiefComplaint = appointment.chiefComplaint
        sinceWhen = appointment.sinceWhen
        trigger = appointment.trigger
        localisation = appointment.localisation
        painText = appointment.painText
        character = appointment.character
        aggravatingFactors = appointment.aggravatingFactors
        relievingFactors = appointment.relievingFactors
        anamnesisNote = appointment.anamnesisNote
        visualFindingsNote = appointment.visualFindingsNote
        examinationNote = appointment.examinationNote
        mainSymptom = appointment.mainSymptom
        updateSinceLast = appointment.updateSinceLast
        hypothesis = appointment.hypothesis
    }

    func json() -> String {
        let data = (try? JSONEncoder().encode(self)) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    static func decode(_ json: String) -> AnamnesisSnapshot? {
        guard let data = json.data(using: .utf8), !json.isEmpty else { return nil }
        return try? JSONDecoder().decode(AnamnesisSnapshot.self, from: data)
    }

    var lines: [(key: String, value: String)] {
        [
            ("field.chiefComplaint", chiefComplaint),
            ("field.sinceWhen", sinceWhen),
            ("field.trigger", trigger),
            ("field.localisation", localisation),
            ("field.painIntensity", painText),
            ("field.character", character),
            ("field.aggravatingFactors", aggravatingFactors),
            ("field.relievingFactors", relievingFactors),
            ("appointment.anamnesisNote", anamnesisNote),
            ("appointment.visual", visualFindingsNote),
            ("appointment.examination", examinationNote),
            ("appointment.mainSymptom", mainSymptom),
            ("appointment.updateSinceLast", updateSinceLast),
            ("appointment.hypothesis", hypothesis)
        ].filter { !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

@Model
final class Patient {
    var patientID: UUID = UUID()
    var name: String = ""
    var dateOfBirth: Date = Date(timeIntervalSince1970: 0)
    var genderRaw: String = PatientGender.notSpecified.rawValue
    var contactNote: String = ""
    var createdAt: Date = Date(timeIntervalSince1970: 0)
    var updatedAt: Date = Date(timeIntervalSince1970: 0)
    var archivedAt: Date? = nil
    @Relationship(deleteRule: .cascade, inverse: \Appointment.patient)
    var appointments: [Appointment] = []

    init(
        name: String,
        dateOfBirth: Date,
        contactNote: String = "",
        gender: PatientGender = .notSpecified,
        now: Date = Date()
    ) {
        self.patientID = UUID()
        self.name = name
        self.dateOfBirth = dateOfBirth
        self.genderRaw = gender.rawValue
        self.contactNote = contactNote
        self.createdAt = now
        self.updatedAt = now
        self.appointments = []
    }

    var gender: PatientGender {
        get { PatientGender(rawValue: genderRaw) ?? .notSpecified }
        set { genderRaw = newValue.rawValue }
    }
}

@Model
final class Appointment {
    var appointmentID: UUID = UUID()
    var startsAt: Date = Date(timeIntervalSince1970: 0)
    var statusRaw: String = AppointmentStatus.planned.rawValue
    var createdAt: Date = Date(timeIntervalSince1970: 0)
    var updatedAt: Date = Date(timeIntervalSince1970: 0)
    var patient: Patient?
    var chiefComplaint: String = ""
    var sinceWhen: String = ""
    var trigger: String = ""
    var localisation: String = ""
    var painText: String = ""
    var character: String = ""
    var aggravatingFactors: String = ""
    var relievingFactors: String = ""
    var anamnesisNote: String = ""
    var visualFindingsNote: String = ""
    var breathing: String = ""
    var skin: String = ""
    var inspectionDirectionRaw: String = ""
    var postureTypeRaw: String = ""
    var inspectionPinsJSON: String = "[]"
    var examinationNote: String = ""
    var mainSymptom: String = ""
    var priorAnamnesisJSON: String = ""
    var safetyJSON: String = ""
    var updateSinceLast: String = ""
    var isFollowUp: Bool = false
    var hypothesis: String = ""
    var examJSON: String = ""
    var treatmentNote: String = ""
    var changeAssessmentRaw: String = ""
    var changeNote: String = ""
    var transcriptsJSON: String = "[]"
    var dictatedFieldsJSON: String = "[]"
    var offersJSON: String = "[]"
    var updateSinceLastDictated: Bool = false
    var updateOffer: String = ""

    init(startsAt: Date, status: AppointmentStatus, now: Date = Date()) {
        self.appointmentID = UUID()
        self.startsAt = startsAt
        self.statusRaw = status.rawValue
        self.createdAt = now
        self.updatedAt = now
    }

    var status: AppointmentStatus {
        get { AppointmentStatus(rawValue: statusRaw) ?? .planned }
        set { statusRaw = newValue.rawValue }
    }

    var changeAssessment: SessionChange? {
        get { SessionChange(rawValue: changeAssessmentRaw) }
        set { changeAssessmentRaw = newValue?.rawValue ?? "" }
    }

    var inspectionDirection: InspectionDirection? {
        get { InspectionDirection(rawValue: inspectionDirectionRaw) }
        set { inspectionDirectionRaw = newValue?.rawValue ?? "" }
    }

    var inspectionFigure: InspectionBodyFigure {
        patient?.gender.bodyFigure ?? .female
    }

    var postureType: PostureType? {
        get { PostureType(rawValue: postureTypeRaw) }
        set { postureTypeRaw = newValue?.rawValue ?? "" }
    }

    var inspectionPins: [InspectionPin] {
        get { InspectionPins.decode(inspectionPinsJSON) }
        set { inspectionPinsJSON = InspectionPins.encode(newValue) }
    }

    var generalExam: GeneralExam {
        get { GeneralExam.decode(examJSON) }
        set { examJSON = GeneralExam.encode(newValue) }
    }

    subscript(field: AnamnesisField) -> String {
        get {
            switch field {
            case .chiefComplaint: chiefComplaint
            case .sinceWhen: sinceWhen
            case .trigger: trigger
            case .localisation: localisation
            case .painIntensity: painText
            case .character: character
            case .aggravatingFactors: aggravatingFactors
            case .relievingFactors: relievingFactors
            }
        }
        set {
            switch field {
            case .chiefComplaint: chiefComplaint = newValue
            case .sinceWhen: sinceWhen = newValue
            case .trigger: trigger = newValue
            case .localisation: localisation = newValue
            case .painIntensity: painText = newValue
            case .character: character = newValue
            case .aggravatingFactors: aggravatingFactors = newValue
            case .relievingFactors: relievingFactors = newValue
            }
        }
    }
}

enum AppointmentFactory {
    static func make(
        for patient: Patient,
        startsAt: Date,
        status: AppointmentStatus,
        now: Date = Date()
    ) -> Appointment {
        let previous = patient.appointments.max { $0.startsAt < $1.startsAt }
        let appointment = Appointment(startsAt: startsAt, status: status, now: now)
        if let previous {
            appointment.isFollowUp = true
            appointment.priorAnamnesisJSON = AnamnesisSnapshot(appointment: previous).json()
        }
        appointment.patient = patient
        if !patient.appointments.contains(where: { $0.appointmentID == appointment.appointmentID }) {
            patient.appointments.append(appointment)
        }
        return appointment
    }
}

enum PatientListFilter {
    static func visible(patients: [Patient], query: String, showArchived: Bool) -> [Patient] {
        patients
            .filter { patient in
                let archived = patient.archivedAt != nil
                guard archived == showArchived else { return false }
                return PatientSearch.matches(name: patient.name, query: query)
            }
            .sorted { PatientSearch.fold($0.name) < PatientSearch.fold($1.name) }
    }
}

enum PatientDeletion {
    static func appointmentCount(_ patient: Patient) -> Int {
        patient.appointments.count
    }
}

enum PracticeLaunch {
    static let dictationRootArgument = "-uiTestDictationRoot"
    static let modelUnavailableArgument = "-uiTestModelUnavailable"

    static var showsDictationTest: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains(dictationRootArgument)
        #else
        false
        #endif
    }
}
