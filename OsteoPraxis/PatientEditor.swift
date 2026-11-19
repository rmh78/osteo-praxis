import SwiftData
import SwiftUI

struct PatientEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var patient: Patient?
    @State private var name: String
    @State private var birthDate: Date
    @State private var contactNote: String

    init(patient: Patient?) {
        self.patient = patient
        _name = State(initialValue: patient?.name ?? "")
        _birthDate = State(initialValue: patient?.dateOfBirth ?? PatientEditor.defaultBirthDate)
        _contactNote = State(initialValue: patient?.contactNote ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("patient.name", text: $name)
                    .accessibilityIdentifier("patient.name")
                DatePicker("patient.birthDate", selection: $birthDate, displayedComponents: .date)
                    .accessibilityIdentifier("patient.birthDate")
                TextField("patient.contact", text: $contactNote, axis: .vertical)
                    .accessibilityIdentifier("patient.contact")
            }
            .navigationTitle(Text(LocalizedStringKey(patient == nil ? "patient.add" : "patient.edit")))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("patient.cancel") { dismiss() }
                        .accessibilityIdentifier("patient.cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("patient.save") { save() }
                        .accessibilityIdentifier("patient.save")
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let now = Date()
        if let patient {
            patient.name = trimmed
            patient.dateOfBirth = birthDate
            patient.contactNote = contactNote.trimmingCharacters(in: .whitespacesAndNewlines)
            patient.updatedAt = now
        } else {
            let created = Patient(
                name: trimmed,
                dateOfBirth: birthDate,
                contactNote: contactNote.trimmingCharacters(in: .whitespacesAndNewlines),
                now: now
            )
            modelContext.insert(created)
        }
        try? modelContext.save()
        dismiss()
    }

    private static var defaultBirthDate: Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        return calendar.date(from: DateComponents(year: 1990, month: 1, day: 1)) ?? Date(timeIntervalSince1970: 0)
    }
}
