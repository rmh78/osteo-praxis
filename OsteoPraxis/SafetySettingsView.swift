import SwiftUI

struct SafetySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    private let defaults: UserDefaults
    @State private var items: [SafetyItemDefinition]
    @State private var path: [String] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        _items = State(initialValue: SafetyCatalog.load(defaults))
    }

    var body: some View {
        NavigationStack(path: $path) {
            Form {
                Section {
                    ForEach($items) { $item in
                        NavigationLink(value: item.key) {
                            Text(rowTitle(item))
                                .foregroundStyle(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .accessibilityIdentifier("safety.catalog.row.\(item.key)")
                    }
                    .onDelete(perform: delete)
                }
            }
            .accessibilityIdentifier("safety.catalog")
            .navigationTitle(Text("settings.open"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: String.self) { key in
                editor(for: key)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("patient.cancel") { dismiss() }
                        .accessibilityIdentifier("settings.cancel")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("safety.catalog.add") { add() }
                        .accessibilityIdentifier("safety.catalog.add")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("patient.save") { save() }
                        .accessibilityIdentifier("safety.catalog.save")
                }
            }
        }
        .accessibilityIdentifier("settings.screen")
    }

    @ViewBuilder
    private func editor(for key: String) -> some View {
        if let index = items.firstIndex(where: { $0.key == key }) {
            Form {
                TextField("safety.catalog.textDE", text: $items[index].textDE)
                    .accessibilityIdentifier("safety.catalog.textDE")
                TextField("safety.catalog.textEN", text: $items[index].textEN)
                    .accessibilityIdentifier("safety.catalog.textEN")
                TextField("safety.catalog.explanationDE", text: $items[index].explanationDE, axis: .vertical)
                    .accessibilityIdentifier("safety.catalog.explanationDE")
                TextField("safety.catalog.explanationEN", text: $items[index].explanationEN, axis: .vertical)
                    .accessibilityIdentifier("safety.catalog.explanationEN")
            }
            .navigationTitle(Text(rowTitle(items[index])))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("patient.save") { save() }
                        .accessibilityIdentifier("safety.catalog.save")
                }
            }
        }
    }

    private func rowTitle(_ item: SafetyItemDefinition) -> String {
        let title = item.textDE.trimmingCharacters(in: .whitespacesAndNewlines)
        if !title.isEmpty { return title }
        let english = item.textEN.trimmingCharacters(in: .whitespacesAndNewlines)
        return english.isEmpty ? item.key : english
    }

    private func add() {
        let item = SafetyItemDefinition(
            key: "custom.\(UUID().uuidString)",
            textDE: "",
            textEN: "",
            explanationDE: "",
            explanationEN: "",
            isActive: true
        )
        items.insert(item, at: 0)
        path = [item.key]
    }

    private func delete(at offsets: IndexSet) {
        let removed = Set(offsets.map { items[$0].key })
        items.remove(atOffsets: offsets)
        path.removeAll { removed.contains($0) }
    }

    private func save() {
        SafetyCatalog.save(items, to: defaults)
        dismiss()
    }
}
