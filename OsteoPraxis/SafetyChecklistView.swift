import SwiftData
import SwiftUI

struct SafetyChecklistView: View {
    var record: SafetyRecord
    var prior: Appointment?
    var onChange: (SafetyRecord) -> Void
    @Environment(\.locale) private var locale
    @State private var rationaleDraft = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            if !SafetyChecklist.isComplete(record) {
                remaining
            }
            if let prior, let priorRecord {
                priorAnswers(prior, priorRecord)
            }
            if record.confirmation != nil {
                Text("safety.confirmed")
                    .font(.body.weight(.semibold))
                    .accessibilityIdentifier("safety.confirmed")
            }
            if SafetyChecklist.showsHint(record) {
                hintAndDecision
            }
            ForEach(record.items) { item in
                itemRow(item)
            }
        }
        .onAppear { rationaleDraft = record.rationale }
        .onChange(of: record.rationale) { _, newValue in
            if newValue != rationaleDraft {
                rationaleDraft = newValue
            }
        }
    }

    private var priorRecord: SafetyRecord? {
        guard let prior else { return nil }
        let loaded = SafetyChecklist.record(from: prior.safetyJSON)
        guard SafetyChecklist.isComplete(loaded) else { return nil }
        return loaded
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("safety.title")
                .font(.title2.weight(.semibold))
            Text("safety.appAddition")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("safety.appAddition")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("safety.checklist")
    }

    private var remaining: some View {
        Text(
            String(
                format: String(localized: String.LocalizationValue("safety.remaining")),
                locale: locale,
                SafetyChecklist.remainingCount(record)
            )
        )
        .font(.body)
        .foregroundStyle(.primary)
        .accessibilityIdentifier("safety.remaining")
    }

    private var hintAndDecision: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("safety.hint")
                .font(.title3)
                .foregroundStyle(.primary)
                .accessibilityIdentifier("safety.hint")
            VStack(spacing: 8) {
                ForEach(SafetyDecision.allCases) { decision in
                    Button {
                        onChange(SafetyChecklist.setDecision(record, decision))
                    } label: {
                        Text(LocalizedStringKey(decision.titleKey))
                            .font(.body)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                    .tint(.primary)
                    .foregroundStyle(.primary)
                    .accessibilityIdentifier("safety.decision.\(decision.rawValue)")
                    .accessibilityAddTraits(record.decision == decision ? .isSelected : [])
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("safety.decision")
            TextField("safety.rationale", text: $rationaleDraft, axis: .vertical)
                .font(.title3)
                .accessibilityIdentifier("safety.rationale")
                .onChange(of: rationaleDraft) { _, newValue in
                    if newValue != record.rationale {
                        onChange(SafetyChecklist.setRationale(record, newValue))
                    }
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func priorAnswers(_ appointment: Appointment, _ priorRecord: SafetyRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("safety.prior")
                .font(.headline)
                .accessibilityIdentifier("safety.prior")
            Text(appointment.startsAt, format: .dateTime.day().month().year())
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("safety.prior.date")
            ForEach(priorRecord.items) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.text(for: locale))
                    if let state = item.state {
                        Text(LocalizedStringKey(state.titleKey))
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityIdentifier("safety.prior.\(item.key)")
            }
            Button("safety.confirmUnchanged") {
                onChange(
                    SafetyChecklist.confirmUnchanged(
                        record,
                        prior: priorRecord,
                        priorAppointmentID: appointment.appointmentID,
                        at: Date()
                    )
                )
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityIdentifier("safety.confirmUnchanged")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private func itemRow(_ item: SafetyItemAnswer) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(item.text(for: locale))
                .font(.title3)
                .foregroundStyle(.primary)
            if !item.explanation(for: locale).isEmpty {
                Text(item.explanation(for: locale))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("safety.explanation.\(item.key)")
            }
            HStack(spacing: 0) {
                ForEach(Array(SafetyAnswerState.allCases.enumerated()), id: \.element) { index, state in
                    if index > 0 {
                        Rectangle()
                            .fill(Color.secondary.opacity(0.35))
                            .frame(width: 1, height: 22)
                    }
                    Button {
                        onChange(SafetyChecklist.answer(record, key: item.key, state: state))
                    } label: {
                        Text(LocalizedStringKey(state.titleKey))
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(item.state == state ? Color.accentColor.opacity(0.22) : Color.clear)
                                    .padding(3)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("safety.answer.\(item.key).\(state.rawValue)")
                    .accessibilityAddTraits(item.state == state ? .isSelected : [])
                }
            }
            .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.secondary.opacity(0.28), lineWidth: 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("safety.item.\(item.key)")
    }
}
