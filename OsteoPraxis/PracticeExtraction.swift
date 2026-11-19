import Foundation

enum VisibleExtraction {
    static func text(
        field: AnamnesisField,
        fields: ExtractedAnamnesis,
        proposals: [AnamnesisField: FieldProposal]
    ) -> String? {
        if let value = fields.text(for: field), !value.isEmpty {
            return value
        }
        guard field == .painIntensity, let proposal = proposals[field] else { return nil }
        let raw = proposal.proposedValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if case .needsCorrection = PainEntry(text: raw) {
            return raw
        }
        return nil
    }

    static func needsCorrection(
        field: AnamnesisField,
        fields: ExtractedAnamnesis,
        proposals: [AnamnesisField: FieldProposal]
    ) -> Bool {
        guard field == .painIntensity, fields.painIntensity == nil else { return false }
        guard let shown = text(field: field, fields: fields, proposals: proposals) else { return false }
        if case .needsCorrection = PainEntry(text: shown) {
            return true
        }
        return false
    }
}

struct AnamnesisFields: Equatable, Sendable {
    var chiefComplaint = ""
    var sinceWhen = ""
    var trigger = ""
    var localisation = ""
    var painText = ""
    var character = ""
    var aggravatingFactors = ""
    var relievingFactors = ""

    func text(for field: AnamnesisField) -> String {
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

    mutating func set(_ value: String, for field: AnamnesisField) {
        switch field {
        case .chiefComplaint: chiefComplaint = value
        case .sinceWhen: sinceWhen = value
        case .trigger: trigger = value
        case .localisation: localisation = value
        case .painIntensity: painText = value
        case .character: character = value
        case .aggravatingFactors: aggravatingFactors = value
        case .relievingFactors: relievingFactors = value
        }
    }
}

struct AppointmentNote: Equatable, Sendable {
    var fields: AnamnesisFields
    var dictated: Set<AnamnesisField>
    var offers: [AnamnesisField: String]
    var updateSinceLast: String
    var updateDictated: Bool
    var updateOffer: String?
    var transcripts: [String]

    static let empty = AppointmentNote(
        fields: AnamnesisFields(),
        dictated: [],
        offers: [:],
        updateSinceLast: "",
        updateDictated: false,
        updateOffer: nil,
        transcripts: []
    )

    static func load(from appointment: Appointment) -> AppointmentNote {
        AppointmentNote(
            fields: AnamnesisFields(
                chiefComplaint: appointment.chiefComplaint,
                sinceWhen: appointment.sinceWhen,
                trigger: appointment.trigger,
                localisation: appointment.localisation,
                painText: appointment.painText,
                character: appointment.character,
                aggravatingFactors: appointment.aggravatingFactors,
                relievingFactors: appointment.relievingFactors
            ),
            dictated: decodeFields(appointment.dictatedFieldsJSON),
            offers: decodeOffers(appointment.offersJSON),
            updateSinceLast: appointment.updateSinceLast,
            updateDictated: appointment.updateSinceLastDictated,
            updateOffer: appointment.updateOffer.isEmpty ? nil : appointment.updateOffer,
            transcripts: decodeTranscripts(appointment.transcriptsJSON)
        )
    }

    func persist(to appointment: Appointment) {
        appointment.chiefComplaint = fields.chiefComplaint
        appointment.sinceWhen = fields.sinceWhen
        appointment.trigger = fields.trigger
        appointment.localisation = fields.localisation
        appointment.painText = fields.painText
        appointment.character = fields.character
        appointment.aggravatingFactors = fields.aggravatingFactors
        appointment.relievingFactors = fields.relievingFactors
        appointment.updateSinceLast = updateSinceLast
        appointment.updateSinceLastDictated = updateDictated
        appointment.updateOffer = updateOffer ?? ""
        appointment.dictatedFieldsJSON = Self.encodeFields(dictated)
        appointment.offersJSON = Self.encodeOffers(offers)
        appointment.transcriptsJSON = Self.encodeTranscripts(transcripts)
        appointment.updatedAt = Date()
    }

    private struct OfferRecord: Codable {
        var field: String
        var text: String
    }

    private static func encodeFields(_ fields: Set<AnamnesisField>) -> String {
        encode(fields.map(\.rawValue).sorted())
    }

    private static func decodeFields(_ json: String) -> Set<AnamnesisField> {
        Set(decode([String].self, json).compactMap(AnamnesisField.init(rawValue:)))
    }

    private static func encodeOffers(_ offers: [AnamnesisField: String]) -> String {
        let records = offers
            .map { OfferRecord(field: $0.key.rawValue, text: $0.value) }
            .sorted { $0.field < $1.field }
        return encode(records)
    }

    private static func decodeOffers(_ json: String) -> [AnamnesisField: String] {
        var result: [AnamnesisField: String] = [:]
        for record in decode([OfferRecord].self, json) {
            guard let field = AnamnesisField(rawValue: record.field) else { continue }
            result[field] = record.text
        }
        return result
    }

    private static func encodeTranscripts(_ transcripts: [String]) -> String {
        encode(transcripts)
    }

    private static func decodeTranscripts(_ json: String) -> [String] {
        decode([String].self, json)
    }

    private static func encode<T: Encodable>(_ value: T) -> String {
        let data = (try? JSONEncoder().encode(value)) ?? Data("[]".utf8)
        return String(decoding: data, as: UTF8.self)
    }

    private static func decode<T: Decodable>(_ type: T.Type, _ json: String) -> T where T: ExpressibleByArrayLiteral {
        guard let data = json.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode(type, from: data)) ?? []
    }
}

enum AppointmentAnamnesis {
    static func prefill(
        transcript: String,
        outcome: ExtractionOutcome?,
        into note: AppointmentNote,
        followUp: Bool
    ) -> AppointmentNote {
        var next = note
        next.transcripts.append(transcript.trimmingCharacters(in: .whitespacesAndNewlines))
        guard let outcome else { return next }

        for field in AnamnesisField.allCases {
            guard let proposal = proposalText(field: field, outcome: outcome) else { continue }
            let current = next.fields.text(for: field)
            if current.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                next.fields.set(proposal, for: field)
                next.dictated.insert(field)
                next.offers.removeValue(forKey: field)
            } else if proposal != current {
                next.offers[field] = proposal
            }
        }

        if followUp {
            let spoken = next.transcripts.last ?? ""
            if next.updateSinceLast.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                next.updateSinceLast = spoken
                next.updateDictated = true
                next.updateOffer = nil
            } else if spoken != next.updateSinceLast {
                next.updateOffer = spoken
            }
        }
        return next
    }

    static func edit(field: AnamnesisField, to text: String, note: AppointmentNote) -> AppointmentNote {
        var next = note
        next.fields.set(text, for: field)
        next.dictated.remove(field)
        next.offers.removeValue(forKey: field)
        return next
    }

    static func confirm(field: AnamnesisField, note: AppointmentNote) -> AppointmentNote {
        var next = note
        next.dictated.remove(field)
        return next
    }

    static func accept(field: AnamnesisField, note: AppointmentNote) -> AppointmentNote {
        var next = note
        guard let offer = next.offers[field] else { return next }
        next.fields.set(offer, for: field)
        next.offers.removeValue(forKey: field)
        next.dictated.insert(field)
        return next
    }

    static func dismiss(field: AnamnesisField, note: AppointmentNote) -> AppointmentNote {
        var next = note
        next.offers.removeValue(forKey: field)
        return next
    }

    static func editUpdate(to text: String, note: AppointmentNote) -> AppointmentNote {
        var next = note
        next.updateSinceLast = text
        next.updateDictated = false
        next.updateOffer = nil
        return next
    }

    static func confirmUpdate(note: AppointmentNote) -> AppointmentNote {
        var next = note
        next.updateDictated = false
        return next
    }

    static func acceptUpdate(note: AppointmentNote) -> AppointmentNote {
        var next = note
        guard let offer = next.updateOffer else { return next }
        next.updateSinceLast = offer
        next.updateOffer = nil
        next.updateDictated = true
        return next
    }

    static func dismissUpdate(note: AppointmentNote) -> AppointmentNote {
        var next = note
        next.updateOffer = nil
        return next
    }

    static func applying(_ outcome: ExtractionOutcome, to fields: AnamnesisFields) -> AnamnesisFields {
        prefill(
            transcript: "",
            outcome: outcome,
            into: AppointmentNote(
                fields: fields,
                dictated: [],
                offers: [:],
                updateSinceLast: "",
                updateDictated: false,
                updateOffer: nil,
                transcripts: []
            ),
            followUp: false
        ).fields
    }

    static func apply(_ outcome: ExtractionOutcome, to appointment: Appointment) {
        let filled = applying(outcome, to: AnamnesisFields(
            chiefComplaint: appointment.chiefComplaint,
            sinceWhen: appointment.sinceWhen,
            trigger: appointment.trigger,
            localisation: appointment.localisation,
            painText: appointment.painText,
            character: appointment.character,
            aggravatingFactors: appointment.aggravatingFactors,
            relievingFactors: appointment.relievingFactors
        ))
        appointment.chiefComplaint = filled.chiefComplaint
        appointment.sinceWhen = filled.sinceWhen
        appointment.trigger = filled.trigger
        appointment.localisation = filled.localisation
        appointment.painText = filled.painText
        appointment.character = filled.character
        appointment.aggravatingFactors = filled.aggravatingFactors
        appointment.relievingFactors = filled.relievingFactors
    }

    private static func proposalText(field: AnamnesisField, outcome: ExtractionOutcome) -> String? {
        if let value = outcome.fields.text(for: field), !value.isEmpty {
            return value
        }
        guard field == .painIntensity, let proposal = outcome.proposals[field] else { return nil }
        let raw = proposal.proposedValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if case .needsCorrection = PainEntry(text: raw) {
            return raw
        }
        return nil
    }
}
