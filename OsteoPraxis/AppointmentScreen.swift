import SwiftData
import SwiftUI

struct AppointmentScreen: View {
    @Bindable var appointment: Appointment
    @Environment(\.modelContext) private var modelContext
    @State private var step: AppointmentStep = .anamnesis
    @State private var hypothesisMissing = false

    var body: some View {
        Form {
            Section {
                DatePicker("appointment.date", selection: $appointment.startsAt)
                    .accessibilityIdentifier("appointment.date")
                Picker("appointment.status", selection: statusBinding) {
                    ForEach(AppointmentStatus.allCases) { status in
                        Text(LocalizedStringKey(status.titleKey)).tag(status)
                    }
                }
                .accessibilityIdentifier("appointment.status")
                Text(LocalizedStringKey(appointment.isFollowUp ? "appointment.followUp" : "appointment.first"))
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier(appointment.isFollowUp ? "appointment.kind.followUp" : "appointment.kind.first")
            }
            Section {
                stepPicker
                Text(LocalizedStringKey(step.titleKey))
                    .font(.title3.weight(.semibold))
                    .accessibilityIdentifier("appointment.stepTitle")
            }
            if hypothesisMissing {
                Section {
                    Text("appointment.hypothesisMissing")
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("appointment.hypothesisMissing")
                }
            }
            stepContent
        }
        .navigationTitle(Text(appointment.startsAt, format: .dateTime.day().month().year().hour().minute()))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("appointment.complete") { complete() }
                    .accessibilityIdentifier("appointment.complete")
            }
        }
        .onChange(of: appointment.hypothesis) { _, newValue in
            let next = AppointmentCompletion.statusAfterHypothesisEdit(hypothesis: newValue, status: appointment.status)
            if next != appointment.status {
                appointment.status = next
            }
            if AppointmentCompletion.canComplete(hypothesis: newValue) {
                hypothesisMissing = false
            }
            appointment.updatedAt = Date()
        }
        .onDisappear { try? modelContext.save() }
        .accessibilityIdentifier("appointment.screen")
    }

    private var statusBinding: Binding<AppointmentStatus> {
        Binding(
            get: { appointment.status },
            set: { appointment.status = $0; appointment.updatedAt = Date() }
        )
    }

    private var stepPicker: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(AppointmentStep.allCases) { item in
                Button {
                    step = item
                } label: {
                    Text(LocalizedStringKey(item.titleKey))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(step == item ? Color.accentColor : Color.secondary)
                .accessibilityIdentifier(item.accessibilityID)
                .accessibilityAddTraits(step == item ? .isSelected : [])
            }
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .anamnesis:
            anamnesis
        case .visualFindings:
            visual
        case .examination:
            examination
        case .therapy:
            therapy
        }
    }

    @ViewBuilder
    private var anamnesis: some View {
        Section {
            Text("appointment.phase.anamnesis")
                .font(.headline)
                .accessibilityIdentifier("appointment.phase.anamnesis")
        }
        if appointment.isFollowUp {
            Section {
                TextField("appointment.updateSinceLast", text: $appointment.updateSinceLast, axis: .vertical)
                    .accessibilityIdentifier("appointment.updateSinceLast")
            }
            Section {
                Text("appointment.prior")
                    .font(.headline)
                    .accessibilityIdentifier("appointment.prior")
                if let snapshot = AnamnesisSnapshot.decode(appointment.priorAnamnesisJSON), !snapshot.lines.isEmpty {
                    ForEach(snapshot.lines, id: \.key) { line in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(LocalizedStringKey(line.key))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(verbatim: line.value)
                                .accessibilityIdentifier("appointment.prior.\(line.key)")
                        }
                    }
                } else {
                    Text("appointment.prior.empty")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("appointment.prior.empty")
                }
            }
        }
        Section {
            field("field.chiefComplaint", text: $appointment.chiefComplaint, id: "appointment.field.chiefComplaint")
            field("field.sinceWhen", text: $appointment.sinceWhen, id: "appointment.field.sinceWhen")
            field("field.trigger", text: $appointment.trigger, id: "appointment.field.trigger")
            field("field.localisation", text: $appointment.localisation, id: "appointment.field.localisation")
            VStack(alignment: .leading, spacing: 4) {
                TextField("field.painIntensity", text: $appointment.painText)
                    .accessibilityIdentifier("appointment.field.painIntensity")
                if case .needsCorrection = PainEntry(text: appointment.painText) {
                    Text("appointment.painNeedsCorrection")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("appointment.painNeedsCorrection")
                }
            }
            field("field.character", text: $appointment.character, id: "appointment.field.character")
            field("field.aggravatingFactors", text: $appointment.aggravatingFactors, id: "appointment.field.aggravatingFactors")
            field("field.relievingFactors", text: $appointment.relievingFactors, id: "appointment.field.relievingFactors")
            TextField("appointment.anamnesisNote", text: $appointment.anamnesisNote, axis: .vertical)
                .accessibilityIdentifier("appointment.anamnesisNote")
        }
    }

    private var visual: some View {
        Section {
            Text("appointment.phase.anamnesis")
                .font(.headline)
            Text("appointment.visual.placeholder")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("appointment.visual.placeholder")
            TextField("appointment.visual", text: $appointment.visualFindingsNote, axis: .vertical)
                .accessibilityIdentifier("appointment.visual")
        }
    }

    private var examination: some View {
        Group {
            Section {
                Text("appointment.phase.anamnesis")
                    .font(.headline)
                TextField("appointment.examination", text: $appointment.examinationNote, axis: .vertical)
                    .accessibilityIdentifier("appointment.examination")
                TextField("appointment.mainSymptom", text: $appointment.mainSymptom, axis: .vertical)
                    .accessibilityIdentifier("appointment.mainSymptom")
            }
            Section {
                Text("appointment.phase.hypothesis")
                    .font(.headline)
                    .accessibilityIdentifier("appointment.phase.hypothesis")
                Text("appointment.hypothesis.hint")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("appointment.hypothesis", text: $appointment.hypothesis, axis: .vertical)
                    .accessibilityIdentifier("appointment.hypothesis")
            }
        }
    }

    private var therapy: some View {
        Section {
            Text("appointment.phase.treatment")
                .font(.headline)
                .accessibilityIdentifier("appointment.phase.treatment")
            TextField("appointment.treatment", text: $appointment.treatmentNote, axis: .vertical)
                .accessibilityIdentifier("appointment.treatment")
            Picker("appointment.change", selection: changeBinding) {
                Text("appointment.change.unset").tag(Optional<SessionChange>.none)
                ForEach(SessionChange.allCases) { change in
                    Text(LocalizedStringKey(change.titleKey)).tag(Optional(change))
                }
            }
            .accessibilityIdentifier("appointment.change")
            TextField("appointment.changeNote", text: $appointment.changeNote, axis: .vertical)
                .accessibilityIdentifier("appointment.changeNote")
        }
    }

    private var changeBinding: Binding<SessionChange?> {
        Binding(
            get: { appointment.changeAssessment },
            set: { appointment.changeAssessment = $0; appointment.updatedAt = Date() }
        )
    }

    private func field(_ title: LocalizedStringKey, text: Binding<String>, id: String) -> some View {
        TextField(title, text: text, axis: .vertical)
            .accessibilityIdentifier(id)
    }

    private func complete() {
        appointment.updatedAt = Date()
        if AppointmentCompletion.canComplete(hypothesis: appointment.hypothesis) {
            appointment.status = .completed
            hypothesisMissing = false
            try? modelContext.save()
        } else {
            hypothesisMissing = true
            step = .examination
            if appointment.status == .completed {
                appointment.status = .inProgress
            }
        }
    }
}
