import SwiftData
import SwiftUI

struct SafetyChecklistView: View {
    var record: SafetyRecord
    var prior: Appointment?
    var onChange: (SafetyRecord) -> Void
    @Environment(\.locale) private var locale
    @Environment(\.osteoTheme) private var theme
    @Environment(\.osteoLayoutWidth) private var layoutWidth
    @State private var rationaleDraft = ""

    private var isWide: Bool {
        layoutWidth >= theme.wideBreakpoint
    }

    var body: some View {
        Group {
            if isWide, let prior, let priorRecord {
                OsteoColumns {
                    checklistColumn(includePrior: false)
                } trailing: {
                    OsteoCard {
                        priorAnswers(prior, priorRecord)
                    }
                }
            } else {
                checklistColumn(includePrior: true)
                    .frame(maxWidth: isWide ? theme.readableMeasure : .infinity, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: isWide ? .center : .leading)
            }
        }
        .onAppear { rationaleDraft = record.rationale }
        .onChange(of: record.rationale) { _, newValue in
            if newValue != rationaleDraft {
                rationaleDraft = newValue
            }
        }
    }

    private func checklistColumn(includePrior: Bool) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            OsteoCard {
                header
            }
            if !SafetyChecklist.isComplete(record) {
                remaining
            }
            if includePrior, let prior, let priorRecord {
                OsteoCard {
                    priorAnswers(prior, priorRecord)
                }
            }
            if record.confirmation != nil {
                Text("safety.confirmed")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.osteoTextPrimary)
                    .accessibilityIdentifier("safety.confirmed")
            }
            if SafetyChecklist.showsHint(record) {
                OsteoCard {
                    hintAndDecision
                }
            }
            ForEach(record.items) { item in
                OsteoCard {
                    itemRow(item)
                }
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
                .foregroundStyle(Color.osteoTextPrimary)
            Text("safety.appAddition")
                .font(.subheadline)
                .foregroundStyle(Color.osteoTextSecondary)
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
        .foregroundStyle(Color.osteoTextPrimary)
        .accessibilityIdentifier("safety.remaining")
    }

    private var hintAndDecision: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            Text("safety.hint")
                .font(.title3)
                .foregroundStyle(Color.osteoTextPrimary)
                .accessibilityIdentifier("safety.hint")
            VStack(spacing: theme.spacing.xs) {
                ForEach(SafetyDecision.allCases) { decision in
                    decisionButton(decision)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("safety.decision")
            OsteoTextField(
                title: "safety.rationale",
                text: $rationaleDraft,
                axis: .vertical,
                identifier: "safety.rationale"
            )
            .onChange(of: rationaleDraft) { _, newValue in
                if newValue != record.rationale {
                    onChange(SafetyChecklist.setRationale(record, newValue))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func decisionButton(_ decision: SafetyDecision) -> some View {
        let selected = record.decision == decision
        return Button {
            onChange(SafetyChecklist.setDecision(record, decision))
        } label: {
            HStack(spacing: theme.spacing.xs) {
                Text(LocalizedStringKey(decision.titleKey))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.osteoTextPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if selected {
                    Text("safety.decision.selected")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.osteoAccentInk)
                        .padding(.horizontal, theme.spacing.xs)
                        .padding(.vertical, 4)
                        .background(Color.osteoAccent, in: Capsule())
                        .accessibilityIdentifier("safety.decision.\(decision.rawValue).selected")
                }
            }
            .padding(.horizontal, theme.spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                selected ? Color.osteoAccentSoft : Color.osteoSubtle,
                in: RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                    .stroke(selected ? Color.osteoAccent : Color.osteoHairline, lineWidth: selected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("safety.decision.\(decision.rawValue)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func priorAnswers(_ appointment: Appointment, _ priorRecord: SafetyRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("safety.prior")
                .font(.headline)
                .foregroundStyle(Color.osteoTextPrimary)
                .accessibilityIdentifier("safety.prior")
            Text(appointment.startsAt, format: .dateTime.day().month().year())
                .font(.subheadline)
                .foregroundStyle(Color.osteoTextSecondary)
                .accessibilityIdentifier("safety.prior.date")
            ForEach(priorRecord.items) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.text(for: locale))
                        .foregroundStyle(Color.osteoTextPrimary)
                    if let state = item.state {
                        Text(LocalizedStringKey(state.titleKey))
                            .foregroundStyle(Color.osteoTextSecondary)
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
            .tint(Color.osteoAccent)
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
                .foregroundStyle(Color.osteoTextPrimary)
            if !item.explanation(for: locale).isEmpty {
                Text(item.explanation(for: locale))
                    .font(.caption)
                    .foregroundStyle(Color.osteoTextSecondary)
                    .accessibilityIdentifier("safety.explanation.\(item.key)")
            }
            OsteoChoiceChips(
                options: SafetyAnswerState.allCases,
                selection: answerBinding(item.key),
                title: { LocalizedStringKey($0.titleKey) },
                identifier: { "safety.answer.\(item.key).\($0.rawValue)" }
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("safety.item.\(item.key)")
    }

    private func answerBinding(_ key: String) -> Binding<SafetyAnswerState?> {
        Binding(
            get: { record.items.first { $0.key == key }?.state },
            set: { state in
                guard let state else { return }
                onChange(SafetyChecklist.answer(record, key: key, state: state))
            }
        )
    }
}
