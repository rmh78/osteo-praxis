import SwiftData
import SwiftUI

struct AppointmentScreen: View {
    @Bindable var appointment: Appointment
    @Bindable var dictation: AppointmentDictation
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.osteoTheme) private var theme
    @Environment(\.osteoLayoutWidth) private var layoutWidth
    @State private var step: AppointmentStep = .anamnesis
    @State private var hypothesisMissing = false
    @FocusState private var hypothesisFocused: Bool
    @State private var confirmDelete = false
    @State private var showMeta = false
    @State private var showOverflow = false
    @ScaledMetric(relativeTo: .body) private var stepMinHeight: CGFloat = 44

    var body: some View {
        VStack(spacing: 0) {
            stepPicker
                .padding(.horizontal, theme.spacing.sm)
                .padding(.vertical, theme.spacing.xs)
            openSystemBar
            appointmentBody
        }
        .frame(maxWidth: readableContentWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.osteoCanvas)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.screen")
        .navigationTitle(appointment.patient?.name ?? "")
        .navigationSubtitle(subtitleText)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                metaButton
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("appointment.complete") { complete() }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.osteoAccent)
                    .accessibilityIdentifier("appointment.complete")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showOverflow = true
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityIdentifier("appointment.more")
                .accessibilityLabel(Text("appointment.more"))
                .confirmationDialog("appointment.more", isPresented: $showOverflow, titleVisibility: .hidden) {
                    Button("appointment.delete", role: .destructive) {
                        confirmDelete = true
                    }
                    .accessibilityIdentifier("appointment.delete")
                    Button("patient.cancel", role: .cancel) {}
                }
            }
        }
        .popover(isPresented: $showMeta, arrowEdge: .top) {
            metaEditor
                .presentationCompactAdaptation(.popover)
        }
        .alert("appointment.delete.confirm", isPresented: $confirmDelete) {
            Button("appointment.delete.confirm.action", role: .destructive) {
                deleteAppointment()
            }
            .accessibilityIdentifier("appointment.delete.confirm.action")
            Button("patient.cancel", role: .cancel) {}
        }
        .onAppear { ensureSafetySnapshot() }
        .task {
            dictation.target = appointment
            await dictation.refresh()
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
    }

    private var statusBinding: Binding<AppointmentStatus> {
        Binding(
            get: { appointment.status },
            set: { appointment.status = $0; appointment.updatedAt = Date() }
        )
    }

    private var subtitleText: Text {
        let date = appointment.startsAt.formatted(.dateTime.day().month().year().hour().minute())
        let status = String(localized: String.LocalizationValue(appointment.status.titleKey))
        return Text("\(date) · \(status)")
    }

    private var metaButton: some View {
        Button {
            showMeta = true
        } label: {
            Image(systemName: "calendar")
                .font(.body)
                .foregroundStyle(Color.osteoTextPrimary)
                .frame(minWidth: 44, minHeight: 44)
                .background(Color.osteoSubtle, in: Capsule())
                .overlay {
                    Capsule().stroke(Color.osteoHairline, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("appointment.meta")
        .accessibilityLabel(Text("appointment.editMeta"))
        .overlay {
            Text(appointment.startsAt, format: .dateTime.day().month().hour().minute())
                .opacity(0)
                .accessibilityIdentifier("appointment.date")
            Text(LocalizedStringKey(appointment.status.titleKey))
                .opacity(0)
                .accessibilityIdentifier("appointment.status")
            Text(LocalizedStringKey(appointment.isFollowUp ? "appointment.followUp" : "appointment.first"))
                .opacity(0)
                .accessibilityIdentifier(appointment.isFollowUp ? "appointment.kind.followUp" : "appointment.kind.first")
        }
    }

    private var metaEditor: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            DatePicker("appointment.date", selection: $appointment.startsAt)
                .accessibilityIdentifier("appointment.date.editor")
            OsteoSegmentedControl(
                options: AppointmentStatus.allCases,
                selection: statusBinding,
                title: { LocalizedStringKey($0.titleKey) }
            )
            .accessibilityIdentifier("appointment.status.editor")
            Text(LocalizedStringKey(appointment.isFollowUp ? "appointment.followUp" : "appointment.first"))
                .foregroundStyle(Color.osteoTextSecondary)
        }
        .padding(theme.spacing.sm)
        .frame(minWidth: 460)
        .background(Color.osteoCard)
    }

    @ViewBuilder
    private var appointmentBody: some View {
        if step == .visualFindings {
            InspectionStep(appointment: appointment)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if step == .examination {
            GeneralExamStep(
                appointment: appointment,
                hypothesisMissing: hypothesisMissing,
                hypothesisFocused: $hypothesisFocused
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                OsteoCard {
                    if showsLockedSafety {
                        safetyChecklist
                    } else {
                        stepContent
                    }
                }
                .padding(theme.spacing.sm)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var stepPicker: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            stepRow
            Text(LocalizedStringKey(examMark.titleKey))
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.osteoTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("appointment.step.examination.status")
        }
    }

    @ViewBuilder
    private var openSystemBar: some View {
        let open = ExamProgress.openSystems(appointment.generalExam)
        if examMark != .done, !open.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("exam.openSystems")
                    .font(.caption.weight(.semibold))
                OpenSystemWrap(spacing: 6) {
                    ForEach(open) { system in
                        Text(LocalizedStringKey(system.titleKey))
                            .font(.caption)
                            .fixedSize(horizontal: true, vertical: true)
                            .accessibilityIdentifier("exam.open.\(system.rawValue)")
                    }
                }
            }
            .padding(.horizontal, theme.spacing.sm)
            .padding(.vertical, theme.spacing.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)
            .accessibilityElement(children: .contain)
        }
    }

    private var stepRow: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(AppointmentStep.allCases) { item in
                Button {
                    step = item
                } label: {
                    Text(LocalizedStringKey(item.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(step == item ? Color.osteoAccentInk : Color.osteoTextPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: stepMinHeight)
                        .background(
                            step == item ? Color.osteoAccent : Color.osteoSubtle,
                            in: RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                                .stroke(step == item ? Color.osteoAccent : Color.osteoHairline, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(item.accessibilityID)
                .accessibilityAddTraits(step == item ? .isSelected : [])
                .overlay(alignment: .trailing) {
                    if item == .therapy, !safetyComplete {
                        Image(systemName: "lock.fill")
                            .font(.caption2)
                            .foregroundStyle(step == item ? Color.osteoAccentInk : Color.osteoTextSecondary)
                            .padding(.trailing, 8)
                            .allowsHitTesting(false)
                            .accessibilityIdentifier("appointment.step.therapy.locked")
                    }
                }
            }
        }
    }

    private var examMark: ExamStepMark {
        ExamProgress.mark(appointment.generalExam, hypothesis: appointment.hypothesis)
    }

    private var readableContentWidth: CGFloat {
        let singleColumn = step != .visualFindings && step != .examination
        if singleColumn, layoutWidth > 0, layoutWidth < theme.wideBreakpoint {
            return theme.readableMeasure
        }
        return .infinity
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .anamnesis:
            anamnesis
        case .visualFindings, .examination:
            EmptyView()
        case .therapy:
            if safetyComplete {
                therapy
            }
        }
    }

    private var anamnesis: some View {
        VStack(alignment: .leading, spacing: 16) {
        VStack(alignment: .leading, spacing: 12) {
            Text("appointment.phase.anamnesis")
                .font(.headline)
                .accessibilityIdentifier("appointment.phase.anamnesis")
        }
        dictationControls
        transcripts
        if appointment.isFollowUp {
            VStack(alignment: .leading, spacing: 12) {
                updateField
            }
            VStack(alignment: .leading, spacing: 12) {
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
        VStack(alignment: .leading, spacing: 12) {
            anamnesisField(.chiefComplaint, title: "field.chiefComplaint", text: $appointment.chiefComplaint, axis: false)
            anamnesisField(.sinceWhen, title: "field.sinceWhen", text: $appointment.sinceWhen)
            anamnesisField(.trigger, title: "field.trigger", text: $appointment.trigger)
            anamnesisField(.localisation, title: "field.localisation", text: $appointment.localisation)
            anamnesisField(.painIntensity, title: "field.painIntensity", text: $appointment.painText, axis: false)
            anamnesisField(.character, title: "field.character", text: $appointment.character)
            anamnesisField(.aggravatingFactors, title: "field.aggravatingFactors", text: $appointment.aggravatingFactors)
            anamnesisField(.relievingFactors, title: "field.relievingFactors", text: $appointment.relievingFactors)
            TextField("appointment.anamnesisNote", text: $appointment.anamnesisNote, axis: .vertical)
                .accessibilityIdentifier("appointment.anamnesisNote")
        }
        safetyChecklist
        }
    }

    @ViewBuilder
    private var dictationControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !dictation.status.canExtract {
                Text("appointment.modelUnavailable")
                    .accessibilityIdentifier("appointment.modelUnavailable")
            }
            ForEach(PipelineMessages.keys(for: dictation.status), id: \.self) { key in
                Text(LocalizedStringKey(key))
                    .accessibilityIdentifier(key)
            }
            switch dictation.phase {
            case .preparing, .recording:
                if case .recording = dictation.phase {
                    Text("appointment.recording")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("appointment.dictation.recording")
                }
                Button {
                    dictation.stop()
                } label: {
                    Label("dictation.stop", systemImage: "stop.fill")
                }
                .disabled(isPreparing)
                .accessibilityIdentifier("appointment.dictate.stop")
            case .transcribing, .extracting:
                ProgressView("dictation.working")
            case .failed(let failure):
                Text(LocalizedStringKey(failure.messageKey))
                    .accessibilityIdentifier(
                        failure == .microphoneDenied ? "appointment.microphoneDenied" : failure.messageKey
                    )
                if failure == .microphoneDenied {
                    Button("failure.openSettings") {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                        UIApplication.shared.open(url)
                    }
                    .accessibilityIdentifier("appointment.openSettings")
                }
                Button("failure.dismiss") {
                    dictation.dismissFailure()
                }
            case .idle:
                if dictation.status.canRecord {
                    Button {
                        Task { await dictation.start() }
                    } label: {
                        Label("dictation.record", systemImage: "mic.fill")
                    }
                    .accessibilityIdentifier("appointment.dictate")
                }
            }
        }
    }

    @ViewBuilder
    private var transcripts: some View {
        let lines = note.transcripts.filter { !$0.isEmpty }
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("appointment.transcripts")
                    .font(.headline)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(verbatim: line)
                        .textSelection(.enabled)
                        .accessibilityIdentifier("appointment.transcript")
                }
            }
        }
    }

    @ViewBuilder
    private var updateField: some View {
        TextField("appointment.updateSinceLast", text: $appointment.updateSinceLast, axis: .vertical)
            .onChange(of: appointment.updateSinceLast) { oldValue, newValue in
                commitUpdateEdit(from: oldValue, to: newValue)
            }
            .accessibilityIdentifier("appointment.updateSinceLast")
        if note.updateDictated {
            HStack {
                Text("appointment.dictated")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("appointment.dictated.updateSinceLast")
                Spacer()
                Button("appointment.confirm") {
                    write(AppointmentAnamnesis.confirmUpdate(note: note))
                }
                .accessibilityIdentifier("appointment.confirm.updateSinceLast")
            }
        }
        if let offer = note.updateOffer {
            Text(verbatim: offer)
                .font(.callout)
                .accessibilityIdentifier("appointment.offer.updateSinceLast")
            HStack {
                Button("appointment.offer.accept") {
                    write(AppointmentAnamnesis.acceptUpdate(note: note))
                }
                .accessibilityIdentifier("appointment.offer.accept.updateSinceLast")
                Button("appointment.offer.dismiss") {
                    write(AppointmentAnamnesis.dismissUpdate(note: note))
                }
                .accessibilityIdentifier("appointment.offer.dismiss.updateSinceLast")
            }
        }
    }

    private var therapy: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("appointment.phase.treatment")
                .font(.headline)
                .accessibilityIdentifier("appointment.phase.treatment")
            if safetyRecord.confirmation != nil {
                Text("safety.confirmed")
                    .accessibilityIdentifier("safety.confirmed")
            }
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

    private var safetyChecklist: some View {
        SafetyChecklistView(
            record: safetyRecord,
            prior: appointment.isFollowUp ? priorAppointment : nil,
            onChange: persistSafety
        )
    }

    private var safetyRecord: SafetyRecord {
        SafetyChecklist.record(from: appointment.safetyJSON)
    }

    private var safetyComplete: Bool {
        SafetyChecklist.isComplete(safetyRecord)
    }

    private var showsLockedSafety: Bool {
        step == .therapy && !safetyComplete
    }

    private var priorAppointment: Appointment? {
        appointment.patient?.appointments
            .filter { $0.appointmentID != appointment.appointmentID }
            .max { $0.startsAt < $1.startsAt }
    }

    private func persistSafety(_ record: SafetyRecord) {
        let previous = SafetyChecklist.record(from: appointment.safetyJSON)
        appointment.safetyJSON = SafetyChecklist.json(record)
        appointment.updatedAt = Date()
        let rationaleOnly = previous.items == record.items
            && previous.decision == record.decision
            && previous.confirmation == record.confirmation
            && previous.rationale != record.rationale
        if !rationaleOnly {
            try? modelContext.save()
        }
    }

    private func ensureSafetySnapshot() {
        let current = SafetyChecklist.record(from: appointment.safetyJSON)
        let next = SafetyChecklist.ensureSnapshot(current, definitions: SafetyCatalog.load(.standard))
        if !current.snapshotted {
            persistSafety(next)
        }
    }

    private var changeBinding: Binding<SessionChange?> {
        Binding(
            get: { appointment.changeAssessment },
            set: { appointment.changeAssessment = $0; appointment.updatedAt = Date() }
        )
    }

    private var isPreparing: Bool {
        if case .preparing = dictation.phase { return true }
        return false
    }

    private var note: AppointmentNote {
        AppointmentNote.load(from: appointment)
    }

    @ViewBuilder
    private func anamnesisField(
        _ field: AnamnesisField,
        title: LocalizedStringKey,
        text: Binding<String>,
        axis: Bool = true
    ) -> some View {
        let ownedByUser = !note.dictated.contains(field)
            && !text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .accessibilityIdentifier("appointment.label.\(field.rawValue)")
            if ownedByUser {
                Text("appointment.entry")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("appointment.entry.\(field.rawValue)")
            }
            fieldInput(title, text: text, field: field, axis: axis)
            if field == .painIntensity, case .needsCorrection = PainEntry(text: text.wrappedValue) {
                Text("appointment.painNeedsCorrection")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("appointment.painNeedsCorrection")
            }
            if note.dictated.contains(field) {
                HStack {
                    Text("appointment.dictated")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("appointment.dictated.\(field.rawValue)")
                    Spacer()
                    Button("appointment.confirm") {
                        write(AppointmentAnamnesis.confirm(field: field, note: note))
                    }
                    .accessibilityIdentifier("appointment.confirm.\(field.rawValue)")
                }
            }
            if let offer = note.offers[field] {
                Text("appointment.proposal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("appointment.proposal.\(field.rawValue)")
                Text(verbatim: offer)
                    .font(.callout)
                    .accessibilityIdentifier("appointment.offer.\(field.rawValue)")
                HStack {
                    Button("appointment.offer.accept") {
                        write(AppointmentAnamnesis.accept(field: field, note: note))
                    }
                    .accessibilityIdentifier("appointment.offer.accept.\(field.rawValue)")
                    Button("appointment.offer.dismiss") {
                        write(AppointmentAnamnesis.dismiss(field: field, note: note))
                    }
                    .accessibilityIdentifier("appointment.offer.dismiss.\(field.rawValue)")
                }
            }
        }
    }

    @ViewBuilder
    private func fieldInput(
        _ title: LocalizedStringKey,
        text: Binding<String>,
        field: AnamnesisField,
        axis: Bool
    ) -> some View {
        Group {
            if axis {
                TextField("", text: text, axis: .vertical)
            } else {
                TextField("", text: text)
            }
        }
        .onChange(of: appointment[field]) { oldValue, newValue in
            commitEdit(field, from: oldValue, to: newValue)
        }
        .accessibilityLabel(Text(title))
        .accessibilityIdentifier("appointment.field.\(field.rawValue)")
    }

    private func commitEdit(_ field: AnamnesisField, from oldValue: String, to newValue: String) {
        let current = AppointmentNote.load(from: appointment)
        if oldValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           current.dictated.contains(field) {
            return
        }
        guard current.dictated.contains(field) || current.offers[field] != nil else { return }
        write(AppointmentAnamnesis.edit(field: field, to: newValue, note: current))
    }

    private func commitUpdateEdit(from oldValue: String, to newValue: String) {
        let current = AppointmentNote.load(from: appointment)
        if oldValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, current.updateDictated {
            return
        }
        guard current.updateDictated || current.updateOffer != nil else { return }
        write(AppointmentAnamnesis.editUpdate(to: newValue, note: current))
    }

    private func write(_ next: AppointmentNote) {
        next.persist(to: appointment)
    }

    private func deleteAppointment() {
        modelContext.delete(appointment)
        try? modelContext.save()
        dismiss()
    }

    private func complete() {
        appointment.updatedAt = Date()
        let outcome = AppointmentCompletion.finish(hypothesis: appointment.hypothesis)
        hypothesisMissing = outcome.showsMissingHypothesis
        hypothesisFocused = outcome.focusesHypothesis
        if outcome.completes {
            appointment.status = .completed
            try? modelContext.save()
        } else {
            step = .examination
            if appointment.status == .completed {
                appointment.status = .inProgress
            }
        }
    }
}

private struct OpenSystemWrap: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .greatestFiniteMagnitude
        let lines = lines(maxWidth: width, subviews: subviews)
        let height = lines.map(\.height).reduce(0, +) + spacing * CGFloat(max(lines.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for line in lines(maxWidth: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for item in line.items {
                item.subview.place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: item.size.width, height: item.size.height)
                )
                x += item.size.width + spacing
            }
            y += line.height + spacing
        }
    }

    private struct Item {
        var subview: LayoutSubview
        var size: CGSize
    }

    private struct Line {
        var items: [Item] = []
        var height: CGFloat = 0
    }

    private func lines(maxWidth: CGFloat, subviews: Subviews) -> [Line] {
        var result: [Line] = []
        var current = Line()
        var used: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let width = min(size.width, maxWidth)
            if !current.items.isEmpty, used + width > maxWidth {
                result.append(current)
                current = Line()
                used = 0
            }
            current.items.append(Item(subview: subview, size: CGSize(width: width, height: size.height)))
            current.height = max(current.height, size.height)
            used += width + spacing
        }
        if !current.items.isEmpty {
            result.append(current)
        }
        return result
    }
}
