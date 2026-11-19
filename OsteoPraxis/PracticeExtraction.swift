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
}

enum AppointmentAnamnesis {
    static func applying(_ outcome: ExtractionOutcome, to fields: AnamnesisFields) -> AnamnesisFields {
        var copy = fields
        func write(_ field: AnamnesisField, _ current: inout String) {
            if let value = outcome.fields.text(for: field), !value.isEmpty {
                current = value
                return
            }
            guard field == .painIntensity, let proposal = outcome.proposals[field] else { return }
            let raw = proposal.proposedValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if case .needsCorrection = PainEntry(text: raw) {
                current = raw
            }
        }
        write(.chiefComplaint, &copy.chiefComplaint)
        write(.sinceWhen, &copy.sinceWhen)
        write(.trigger, &copy.trigger)
        write(.localisation, &copy.localisation)
        write(.painIntensity, &copy.painText)
        write(.character, &copy.character)
        write(.aggravatingFactors, &copy.aggravatingFactors)
        write(.relievingFactors, &copy.relievingFactors)
        return copy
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
}
