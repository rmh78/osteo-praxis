import SwiftData
import SwiftUI

struct PracticeRoot: View {
    @Bindable var session: DictationSession
    @Bindable var dictation: AppointmentDictation
    @Bindable var lock: AppLock
    var gate: DistributionGate
    @Environment(\.modelContext) private var modelContext
    @Query private var patients: [Patient]
    @State private var query = ""
    @State private var editor: EditorRoute?
    @State private var showDictation = false
    @State private var showArchived = false
    @State private var selectedPatientID: UUID?
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @State private var appointmentPath = NavigationPath()
    @State private var pendingAppointmentID: UUID?
    @State private var showSettings = false
    @State private var layoutWidth: CGFloat = 0
    @Environment(\.osteoTheme) private var theme

    private var filtered: [Patient] {
        PatientListFilter.visible(patients: patients, query: query, showArchived: showArchived)
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            List(selection: $selectedPatientID) {
                Section {
                    TextField("patient.search", text: $query)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("patient.search")
                }
                if filtered.isEmpty {
                    Text(LocalizedStringKey(emptyListKey))
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier(emptyListKey)
                } else {
                    ForEach(filtered) { patient in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(patient.name)
                                .font(.headline)
                            Text(patient.dateOfBirth, format: .dateTime.day().month().year())
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .tag(patient.patientID)
                        .accessibilityIdentifier("patient.row.\(patient.name)")
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            if patient.archivedAt == nil {
                                Button("patient.archive") {
                                    archive(patient)
                                }
                                .tint(.orange)
                                .accessibilityIdentifier("patient.archive")
                            } else {
                                Button("patient.unarchive") {
                                    patient.archivedAt = nil
                                    patient.updatedAt = Date()
                                    try? modelContext.save()
                                }
                                .accessibilityIdentifier("patient.unarchive")
                            }
                        }
                    }
                }
            }
            .navigationTitle(Text("patient.list.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if gate.channel == .internal {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("practice.openDictation") { showDictation = true }
                            .accessibilityIdentifier("practice.openDictation")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("patient.add", systemImage: "plus") {
                        editor = .create
                    }
                    .accessibilityIdentifier("patient.add")
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("settings.open", systemImage: "gearshape") { showSettings = true }
                            .accessibilityIdentifier("settings.open")
                        Button("patient.showArchived") {
                            showArchived.toggle()
                            selectedPatientID = nil
                        }
                        .accessibilityIdentifier("patient.showArchived")
                        .accessibilityAddTraits(showArchived ? .isSelected : [])
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityIdentifier("patient.more")
                    .accessibilityLabel(Text("patient.more"))
                }
            }
            .accessibilityIdentifier("patient.list")
        } detail: {
            NavigationStack(path: $appointmentPath) {
                if let selectedPatientID, let patient = patients.first(where: { $0.patientID == selectedPatientID }) {
                    PatientDetail(patient: patient, dictation: dictation, path: $appointmentPath)
                } else {
                    Text("patient.detail.placeholder")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("patient.detail.placeholder")
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .navigationSplitViewColumnWidth(min: 260, ideal: 320, max: 380)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            layoutWidth = width
            updateColumnVisibility()
        }
        .environment(\.osteoLayoutWidth, layoutWidth)
        .onChange(of: appointmentPath.count) { _, _ in
            updateColumnVisibility()
        }
        .onChange(of: selectedPatientID) { _, _ in
            appointmentPath = NavigationPath()
            if let pendingAppointmentID {
                appointmentPath.append(AppointmentRoute(id: pendingAppointmentID))
                self.pendingAppointmentID = nil
            }
        }
        .sheet(isPresented: $showSettings) {
            SafetySettingsView()
        }
        .sheet(item: $editor) { route in
            PatientEditor(patient: route.patient) { outcome in
                handleCreatedPatient(outcome)
            }
        }
        .fullScreenCover(isPresented: $showDictation) {
            DictationTestView(session: session, lock: lock, gate: gate) {
                showDictation = false
            }
        }
        .task {
            try? PracticeSeed.installIfRequested(in: modelContext)
        }
    }

    private var emptyListKey: String {
        if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "patient.search.empty"
        }
        return showArchived ? "patient.archived.empty" : "patient.empty"
    }

    private func updateColumnVisibility() {
        if appointmentPath.isEmpty {
            columnVisibility = .all
        } else if layoutWidth > 0, layoutWidth < theme.wideBreakpoint {
            columnVisibility = .detailOnly
        } else {
            columnVisibility = .all
        }
    }

    private func archive(_ patient: Patient) {
        patient.archivedAt = Date()
        patient.updatedAt = Date()
        if selectedPatientID == patient.patientID {
            selectedPatientID = nil
        }
        try? modelContext.save()
    }

    private func handleCreatedPatient(_ outcome: PatientEditorOutcome) {
        switch outcome {
        case .saved(let patient):
            selectedPatientID = patient.patientID
        case .savedAndStarted(let patient):
            let appointment = AppointmentFactory.make(for: patient, startsAt: Date(), status: .inProgress)
            modelContext.insert(appointment)
            patient.updatedAt = Date()
            try? modelContext.save()
            pendingAppointmentID = appointment.appointmentID
            if selectedPatientID == patient.patientID {
                appointmentPath = NavigationPath()
                appointmentPath.append(AppointmentRoute(id: appointment.appointmentID))
                pendingAppointmentID = nil
            } else {
                selectedPatientID = patient.patientID
            }
        }
    }
}

private enum EditorRoute: Identifiable {
    case create
    case edit(Patient)

    var id: String {
        switch self {
        case .create: "create"
        case .edit(let patient): patient.patientID.uuidString
        }
    }

    var patient: Patient? {
        switch self {
        case .create: nil
        case .edit(let patient): patient
        }
    }
}

struct PatientDetail: View {
    @Bindable var patient: Patient
    @Bindable var dictation: AppointmentDictation
    @Binding var path: NavigationPath
    @Environment(\.modelContext) private var modelContext
    @State private var editor: EditorRoute?
    @State private var planning = false
    @State private var confirmDelete = false

    private var appointments: [Appointment] {
        patient.appointments.sorted { $0.startsAt > $1.startsAt }
    }

    var body: some View {
        List {
            Section("patient.record") {
                LabeledContent("patient.name", value: patient.name)
                    .accessibilityIdentifier("patient.detail.name")
                LabeledContent("patient.birthDate") {
                    Text(patient.dateOfBirth, format: .dateTime.day().month().year())
                }
                if !patient.contactNote.isEmpty {
                    LabeledContent("patient.contact", value: patient.contactNote)
                        .accessibilityIdentifier("patient.detail.contact")
                }
            }
            Section("patient.appointments") {
                if appointments.isEmpty {
                    Text("patient.appointment.empty")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("patient.appointment.empty")
                } else {
                    ForEach(appointments) { appointment in
                        NavigationLink(value: AppointmentRoute(id: appointment.appointmentID)) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(appointment.startsAt, format: .dateTime.day().month().year().hour().minute())
                                Text(LocalizedStringKey(appointment.status.titleKey))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityIdentifier(appointment.isFollowUp ? "appointment.row.followUp" : "appointment.row.first")
                    }
                }
            }
        }
        .navigationTitle(patient.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("appointment.now") { createNow() }
                    .accessibilityIdentifier("appointment.now")
            }
            ToolbarItem(placement: .secondaryAction) {
                Button("appointment.create") { planning = true }
                    .accessibilityIdentifier("appointment.create")
            }
            ToolbarItem(placement: .topBarLeading) {
                Button("patient.edit") { editor = .edit(patient) }
                    .accessibilityIdentifier("patient.edit")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("patient.delete", role: .destructive) { confirmDelete = true }
                    .accessibilityIdentifier("patient.delete")
            }
        }
        .alert(patientDeleteTitle, isPresented: $confirmDelete) {
            Button("patient.delete.confirm.action", role: .destructive) {
                deletePatient()
            }
            .accessibilityIdentifier("patient.delete.confirm.action")
            Button("patient.cancel", role: .cancel) {}
        }
        .navigationDestination(for: AppointmentRoute.self) { route in
            appointmentScreen(route)
        }
        .sheet(isPresented: $planning) {
            PlanAppointmentSheet(patient: patient)
        }
        .sheet(item: $editor) { route in
            PatientEditor(patient: route.patient)
        }
        .accessibilityIdentifier("patient.detail")
    }

    @ViewBuilder
    private func appointmentScreen(_ route: AppointmentRoute) -> some View {
        if let appointment = patient.appointments.first(where: { $0.appointmentID == route.id }) {
            AppointmentScreen(appointment: appointment, dictation: dictation)
        }
    }

    private var patientDeleteTitle: String {
        String(
            format: String(localized: String.LocalizationValue("patient.delete.confirm")),
            locale: .current,
            PatientDeletion.appointmentCount(patient)
        )
    }

    private func deletePatient() {
        modelContext.delete(patient)
        try? modelContext.save()
    }

    private func createNow() {
        let appointment = AppointmentFactory.make(for: patient, startsAt: Date(), status: .inProgress)
        modelContext.insert(appointment)
        patient.updatedAt = Date()
        try? modelContext.save()
        path.append(AppointmentRoute(id: appointment.appointmentID))
    }
}

struct AppointmentRoute: Hashable, Identifiable {
    var id: UUID
}

private struct PlanAppointmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var patient: Patient
    @State private var startsAt = Date().addingTimeInterval(86_400)

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("appointment.date", selection: $startsAt)
                    .accessibilityIdentifier("appointment.plan.date")
            }
            .navigationTitle(Text("appointment.create"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("patient.cancel") { dismiss() }
                        .accessibilityIdentifier("appointment.plan.cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("patient.save") { save() }
                        .accessibilityIdentifier("appointment.plan.save")
                }
            }
        }
    }

    private func save() {
        let appointment = AppointmentFactory.make(for: patient, startsAt: startsAt, status: .planned)
        modelContext.insert(appointment)
        patient.updatedAt = Date()
        try? modelContext.save()
        dismiss()
    }
}
