import SwiftData
import SwiftUI

enum PatientEditorOutcome {
    case saved(Patient)
    case savedAndStarted(Patient)
}

struct PatientEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.osteoTheme) private var theme

    var patient: Patient?
    var onComplete: ((PatientEditorOutcome) -> Void)?
    @State private var name: String
    @State private var birthDate: Date
    @State private var gender: PatientGender
    @State private var contactNote: String

    init(patient: Patient?, onComplete: ((PatientEditorOutcome) -> Void)? = nil) {
        self.patient = patient
        self.onComplete = onComplete
        _name = State(initialValue: patient?.name ?? "")
        _birthDate = State(initialValue: patient?.dateOfBirth ?? PatientEditor.defaultBirthDate)
        _gender = State(initialValue: patient?.gender ?? .notSpecified)
        _contactNote = State(initialValue: patient?.contactNote ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                OsteoCard {
                    VStack(alignment: .leading, spacing: theme.spacing.sm) {
                        OsteoTextField(
                            title: "patient.name",
                            text: $name,
                            identifier: "patient.name"
                        )
                        DatePicker("patient.birthDate", selection: $birthDate, displayedComponents: .date)
                            .frame(minHeight: 44)
                            .accessibilityIdentifier("patient.birthDate")
                        VStack(alignment: .leading, spacing: theme.spacing.xs) {
                            Text("patient.gender")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.osteoTextPrimary)
                            OsteoSegmentedControl(
                                options: PatientGender.allCases,
                                selection: $gender,
                                title: { LocalizedStringKey($0.titleKey) },
                                identifier: { "patient.gender.\($0.rawValue)" }
                            )
                        }
                        .accessibilityElement(children: .contain)
                        .accessibilityIdentifier("patient.gender")
                        OsteoTextField(
                            title: "patient.contact",
                            text: $contactNote,
                            axis: .vertical,
                            identifier: "patient.contact"
                        )
                        if patient == nil {
                            Button("patient.saveAndStartFirst") {
                                save(startFirstAppointment: true)
                            }
                            .buttonStyle(.bordered)
                            .tint(Color.osteoAccent)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .disabled(!canSave)
                            .accessibilityIdentifier("patient.saveAndStartFirst")
                        }
                    }
                }
                .padding(theme.spacing.sm)
            }
            .background(Color.osteoCanvas)
            .navigationTitle(Text(LocalizedStringKey(patient == nil ? "patient.add" : "patient.edit")))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("patient.cancel") { dismiss() }
                        .accessibilityIdentifier("patient.cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("patient.save") { save(startFirstAppointment: false) }
                        .accessibilityIdentifier("patient.save")
                        .disabled(!canSave)
                }
            }
        }
        .accessibilityIdentifier("patient.editor")
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func save(startFirstAppointment: Bool) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let now = Date()
        let saved: Patient
        if let patient {
            patient.name = trimmed
            patient.dateOfBirth = birthDate
            patient.gender = gender
            patient.contactNote = contactNote.trimmingCharacters(in: .whitespacesAndNewlines)
            patient.updatedAt = now
            saved = patient
        } else {
            let created = Patient(
                name: trimmed,
                dateOfBirth: birthDate,
                contactNote: contactNote.trimmingCharacters(in: .whitespacesAndNewlines),
                gender: gender,
                now: now
            )
            modelContext.insert(created)
            saved = created
        }
        try? modelContext.save()
        if patient == nil {
            if startFirstAppointment {
                onComplete?(.savedAndStarted(saved))
            } else {
                onComplete?(.saved(saved))
            }
        }
        dismiss()
    }

    private static var defaultBirthDate: Date {
        Calendar.current.date(from: DateComponents(year: 1990, month: 1, day: 1)) ?? Date(timeIntervalSince1970: 0)
    }
}
