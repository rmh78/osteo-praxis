import SwiftUI

struct GeneralExamStep: View {
    @Bindable var appointment: Appointment
    var hypothesisMissing: Bool
    var hypothesisFocused: FocusState<Bool>.Binding
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.locale) private var locale
    @State private var spinalSegment = ""
    @State private var spinalMotion: SpinalMotion?
    @State private var spinalSide: PatientSide?
    @State private var customPatterns: [String] = []
    @State private var customStructures: [String] = []

    var body: some View {
        Group {
            if sizeClass == .compact {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                    legend
                    systemColumn
                            detailColumn
                        }
                        .padding(16)
                    }
                    .onChange(of: hypothesisMissing) { _, missing in
                        focusHypothesis(proxy, missing: missing)
                    }
                    .onAppear {
                        reloadCatalog()
                        focusHypothesis(proxy, missing: hypothesisMissing)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    legend
                    HStack(alignment: .top, spacing: 16) {
                        ScrollView { systemColumn }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ScrollViewReader { proxy in
                            ScrollView { detailColumn }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .onChange(of: hypothesisMissing) { _, missing in
                                    focusHypothesis(proxy, missing: missing)
                                }
                                .onAppear {
                                    if hypothesisMissing {
                                        focusHypothesis(proxy, missing: true)
                                    }
                                }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .onAppear { reloadCatalog() }
            }
        }
        .accessibilityIdentifier("exam.screen")
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("appointment.inspection.schoolFlow")
                    .font(.caption.weight(.semibold))
                Text("exam.legend.school")
                    .font(.caption)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityIdentifier("exam.legend.school")
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("safety.appAddition")
                    .font(.caption.weight(.semibold))
                Text("exam.legend.addition")
                    .font(.caption)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityIdentifier("exam.legend.addition")
        }
        .foregroundStyle(.secondary)
    }

    private var systemColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("exam.section.palpation", marker: .school, identifier: "exam.section.palpation")
            Toggle("exam.inspectionReviewed", isOn: inspectionReviewed)
                .accessibilityIdentifier("exam.inspectionReviewed")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(appointment.generalExam.systems) { entry in
                    systemCard(entry)
                }
            }
        }
    }

    private var detailColumn: some View {
        VStack(alignment: .leading, spacing: 20) {
            testSection
            spinalSection
            leadingSection
            hypothesisSection
        }
    }

    private var testSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("exam.section.tests", marker: .school, identifier: "exam.section.tests")
            Button("exam.test.add") {
                update { $0.tests.append(.empty()) }
            }
            .accessibilityIdentifier("exam.test.add")
            ForEach(appointment.generalExam.tests) { row in
                testRow(row)
            }
        }
    }

    private var spinalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("exam.spinal.title", marker: .addition, identifier: "exam.section.spinal")
            TextField("exam.spinal.segment", text: $spinalSegment)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.spinal.segment")
            choiceRow(SpinalMotion.allCases, selected: spinalMotion, idPrefix: "exam.spinal.motion") { motion in
                Text(verbatim: motion.label)
            } choose: { motion in
                spinalMotion = motion
            }
            sideChoices(selected: spinalSide, idPrefix: "exam.spinal.side") { side in
                spinalSide = side
            }
            Button("exam.spinal.add") {
                guard let spinalMotion, let spinalSide else { return }
                let segment = spinalSegment.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !segment.isEmpty else { return }
                update {
                    $0.spinal.append(
                        SpinalNotation(id: UUID(), segment: segment, motion: spinalMotion, side: spinalSide)
                    )
                }
                spinalSegment = ""
                self.spinalMotion = nil
                self.spinalSide = nil
            }
            .disabled(!canAddSpinal)
            .accessibilityIdentifier("exam.spinal.add")
            ForEach(appointment.generalExam.spinal) { chip in
                spinalChip(chip)
            }
        }
    }

    private var leadingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("exam.leadingSystem", marker: .school, identifier: "exam.section.leading")
            Picker("exam.leadingSystem", selection: leadingSystem) {
                Text("exam.leadingSystem.none").tag(Optional<ExamSystem>.none)
                ForEach(ExamSystem.allCases) { system in
                    Text(LocalizedStringKey(system.titleKey)).tag(Optional(system))
                }
            }
            .accessibilityIdentifier("exam.leadingSystem")
            .accessibilityValue(Text(LocalizedStringKey(leadingValueKey)))
            TextField("exam.leadingNote", text: leadingNote, axis: .vertical)
                .lineLimit(1...4)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.leadingNote")
        }
    }

    private var hypothesisSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle(
                "exam.section.hypothesis",
                marker: .school,
                identifier: "appointment.phase.hypothesis"
            )
            Text("appointment.hypothesis.hint")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("appointment.hypothesis.hint")
            if hypothesisMissing {
                Text("appointment.hypothesisMissing")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("appointment.hypothesisMissing")
            }
            TextField("appointment.hypothesis", text: $appointment.hypothesis, axis: .vertical)
                .lineLimit(2...6)
                .focused(hypothesisFocused)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled()
                .accessibilityIdentifier("appointment.hypothesis")
                .id("exam.hypothesis")
            Button("exam.dysfunction.add") {
                update { $0.dysfunctions.append(.empty()) }
            }
            .accessibilityIdentifier("exam.dysfunction.add")
            ForEach(appointment.generalExam.dysfunctions) { row in
                dysfunctionRow(row)
            }
            TextField("exam.timeOrder", text: timeOrder, axis: .vertical)
                .lineLimit(1...4)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.timeOrder")
        }
    }

    private func systemCard(_ entry: SystemExamEntry) -> some View {
        let open = entry.quickTest.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return VStack(alignment: .leading, spacing: 8) {
            Text(LocalizedStringKey(entry.system.titleKey))
                .font(.subheadline.weight(.semibold))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("exam.system.\(entry.system.rawValue).title")
            ForEach(SystemExamState.allCases) { state in
                Button {
                    update { exam in
                        guard let index = exam.systems.firstIndex(where: { $0.system == entry.system }) else { return }
                        exam.systems[index].state = state
                    }
                } label: {
                    Text(LocalizedStringKey(state.titleKey))
                        .font(.caption.weight(.semibold))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(entry.state == state ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.10))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("exam.system.\(entry.system.rawValue).state.\(state.rawValue)")
                .accessibilityAddTraits(entry.state == state ? .isSelected : [])
            }
            TextField("exam.quickTest", text: quickTest(entry.system), axis: .vertical)
                .lineLimit(1...3)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.system.\(entry.system.rawValue).quickTest")
            TextField("exam.note", text: note(entry.system), axis: .vertical)
                .lineLimit(1...3)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.system.\(entry.system.rawValue).note")
            if open {
                Text("exam.open")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("exam.system.\(entry.system.rawValue).open")
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.secondary.opacity(0.06))
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("exam.system.\(entry.system.rawValue)")
    }

    private func testRow(_ row: ExamTestRow) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("exam.test.system", selection: testSystem(row.id)) {
                Text("exam.unset").tag(Optional<ExamSystem>.none)
                ForEach(ExamSystem.allCases) { system in
                    Text(LocalizedStringKey(system.titleKey)).tag(Optional(system))
                }
            }
            .accessibilityIdentifier("exam.test.\(row.id.uuidString).system")
            HStack(spacing: 8) {
                TextField("exam.test.region", text: testText(row.id, \.region))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("exam.test.\(row.id.uuidString).region")
                TextField("exam.test.name", text: testText(row.id, \.name))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("exam.test.\(row.id.uuidString).name")
            }
            Text("appointment.inspection.side.label")
                .font(.caption.weight(.semibold))
                .accessibilityIdentifier("exam.test.\(row.id.uuidString).sideLabel")
            sideChoices(selected: row.side, idPrefix: "exam.test.\(row.id.uuidString).side") { side in
                update { exam in
                    guard let index = exam.tests.firstIndex(where: { $0.id == row.id }) else { return }
                    exam.tests[index].side = side
                }
            }
            if row.side == nil {
                Text("exam.test.sideMissing")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("exam.test.\(row.id.uuidString).incomplete")
            }
            choiceRow(TestResultKind.allCases, selected: row.result, idPrefix: "exam.test.\(row.id.uuidString).result") { kind in
                Text(LocalizedStringKey(kind.titleKey))
            } choose: { kind in
                update { exam in
                    guard let index = exam.tests.firstIndex(where: { $0.id == row.id }) else { return }
                    exam.tests[index].result = kind
                }
            }
            TextField("exam.resultText", text: testText(row.id, \.resultText))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.test.\(row.id.uuidString).resultText")
            Button("exam.test.delete", role: .destructive) {
                update { $0.tests.removeAll { $0.id == row.id } }
            }
            .accessibilityIdentifier("exam.test.\(row.id.uuidString).delete")
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.secondary.opacity(0.06))
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("exam.test.row.\(row.id.uuidString)")
    }

    private func spinalChip(_ chip: SpinalNotation) -> some View {
        let label = SpinalChipText.render(
            segment: chip.segment,
            motion: chip.motion,
            side: chip.side,
            languageCode: languageCode
        )
        return HStack(alignment: .center, spacing: 8) {
            Text(verbatim: label)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("exam.spinal.chip.\(chip.id.uuidString)")
            Spacer(minLength: 8)
            Button("exam.spinal.delete", role: .destructive) {
                update { $0.spinal.removeAll { $0.id == chip.id } }
            }
            .accessibilityIdentifier("exam.spinal.chip.\(chip.id.uuidString).delete")
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.accentColor.opacity(0.12))
        )
    }

    private func dysfunctionRow(_ row: DysfunctionRow) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("exam.test.system", selection: dysfunctionSystem(row.id)) {
                Text("exam.unset").tag(Optional<ExamSystem>.none)
                ForEach(ExamSystem.allCases) { system in
                    Text(LocalizedStringKey(system.titleKey)).tag(Optional(system))
                }
            }
            .accessibilityIdentifier("exam.dysfunction.\(row.id.uuidString).system")
            HStack(alignment: .top, spacing: 8) {
                catalogField(
                    title: "exam.dysfunction.structure",
                    text: dysfunctionText(row.id, \.structure),
                    identifier: "exam.dysfunction.\(row.id.uuidString).structure",
                    suggestions: DysfunctionCatalog.suggestions(
                        prefix: row.structure,
                        catalog: DysfunctionCatalog.structures,
                        custom: customStructures
                    ),
                    suggestionPrefix: "exam.dysfunction.\(row.id.uuidString).structureSuggestion",
                    saveTitle: "exam.dysfunction.saveStructure",
                    saveIdentifier: "exam.dysfunction.\(row.id.uuidString).saveStructure",
                    canSave: canSave(row.structure, catalog: DysfunctionCatalog.structures, custom: customStructures)
                ) {
                    customStructures = ExamCustomCatalog.add(
                        row.structure,
                        forKey: ExamCustomCatalog.structuresKey,
                        defaults: .standard
                    )
                } choose: { match in
                    update { exam in
                        guard let index = exam.dysfunctions.firstIndex(where: { $0.id == row.id }) else { return }
                        exam.dysfunctions[index].structure = match
                    }
                }
                catalogField(
                    title: "exam.dysfunction.pattern",
                    text: dysfunctionText(row.id, \.pattern),
                    identifier: "exam.dysfunction.\(row.id.uuidString).pattern",
                    suggestions: DysfunctionCatalog.suggestions(
                        prefix: row.pattern,
                        catalog: DysfunctionCatalog.patterns,
                        custom: customPatterns
                    ),
                    suggestionPrefix: "exam.dysfunction.\(row.id.uuidString).suggestion",
                    saveTitle: "exam.dysfunction.savePattern",
                    saveIdentifier: "exam.dysfunction.\(row.id.uuidString).savePattern",
                    canSave: canSave(row.pattern, catalog: DysfunctionCatalog.patterns, custom: customPatterns)
                ) {
                    customPatterns = ExamCustomCatalog.add(
                        row.pattern,
                        forKey: ExamCustomCatalog.patternsKey,
                        defaults: .standard
                    )
                } choose: { match in
                    update { exam in
                        guard let index = exam.dysfunctions.firstIndex(where: { $0.id == row.id }) else { return }
                        exam.dysfunctions[index].pattern = match
                    }
                }
            }
            sideChoices(selected: row.side, idPrefix: "exam.dysfunction.\(row.id.uuidString).side") { side in
                update { exam in
                    guard let index = exam.dysfunctions.firstIndex(where: { $0.id == row.id }) else { return }
                    exam.dysfunctions[index].side = side
                }
            }
            TextField("exam.dysfunction.direction", text: dysfunctionText(row.id, \.direction))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("exam.dysfunction.\(row.id.uuidString).direction")
            HStack(spacing: 8) {
                ForEach(DysfunctionRank.allCases) { rank in
                    Button {
                        update { exam in
                            guard let index = exam.dysfunctions.firstIndex(where: { $0.id == row.id }) else { return }
                            exam.dysfunctions[index].rank = rank
                        }
                    } label: {
                        Text(LocalizedStringKey(rank.titleKey))
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(row.rank == rank ? Color.accentColor : Color.secondary)
                    .accessibilityIdentifier("exam.dysfunction.\(row.id.uuidString).rank.\(rank.rawValue)")
                    .accessibilityAddTraits(row.rank == rank ? .isSelected : [])
                }
            }
            Button("exam.dysfunction.delete", role: .destructive) {
                update { $0.dysfunctions.removeAll { $0.id == row.id } }
            }
            .accessibilityIdentifier("exam.dysfunction.\(row.id.uuidString).delete")
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.secondary.opacity(0.06))
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("exam.dysfunction.row.\(row.id.uuidString)")
    }

    private func catalogField(
        title: LocalizedStringKey,
        text: Binding<String>,
        identifier: String,
        suggestions: [String],
        suggestionPrefix: String,
        saveTitle: LocalizedStringKey,
        saveIdentifier: String,
        canSave: Bool,
        save: @escaping () -> Void,
        choose: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField(title, text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier(identifier)
            if !suggestions.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(suggestions.prefix(8)), id: \.self) { match in
                            Button {
                                choose(match)
                            } label: {
                                Text(verbatim: match)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.secondary.opacity(0.12), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("\(suggestionPrefix).\(match)")
                        }
                    }
                }
            }
            if canSave {
                Button(saveTitle, action: save)
                    .accessibilityIdentifier(saveIdentifier)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sectionTitle(
        _ title: LocalizedStringKey,
        marker: FieldOrigin,
        identifier: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(identifier)
            Text(marker == .school ? "appointment.inspection.schoolFlow" : "safety.appAddition")
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("\(identifier).marker")
        }
    }

    private func sideChoices(
        selected: PatientSide?,
        idPrefix: String,
        choose: @escaping (PatientSide) -> Void
    ) -> some View {
        ViewThatFits(in: .horizontal) {
            sideRow(selected: selected, idPrefix: idPrefix, font: .subheadline, choose: choose)
            sideRow(selected: selected, idPrefix: idPrefix, font: .caption, choose: choose)
            sideRow(selected: selected, idPrefix: idPrefix, font: .caption2, choose: choose)
        }
    }

    private func sideRow(
        selected: PatientSide?,
        idPrefix: String,
        font: Font,
        choose: @escaping (PatientSide) -> Void
    ) -> some View {
        HStack(spacing: 4) {
            ForEach(PatientSide.editorCases) { side in
                Button {
                    choose(side)
                } label: {
                    Text(LocalizedStringKey(side.titleKey))
                        .font(font.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(selected == side ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.10))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("\(idPrefix).\(side.rawValue)")
                .accessibilityAddTraits(selected == side ? .isSelected : [])
            }
        }
    }

    private func choiceRow<Item: Identifiable & Equatable>(
        _ items: [Item],
        selected: Item?,
        idPrefix: String,
        label: @escaping (Item) -> Text,
        choose: @escaping (Item) -> Void
    ) -> some View where Item.ID == String {
        HStack(spacing: 4) {
            ForEach(items) { item in
                Button {
                    choose(item)
                } label: {
                    label(item)
                        .font(.caption.weight(.semibold))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(selected == item ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.10))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("\(idPrefix).\(item.id)")
                .accessibilityAddTraits(selected == item ? .isSelected : [])
            }
        }
    }

    private func focusHypothesis(_ proxy: ScrollViewProxy, missing: Bool) {
        guard missing else { return }
        hypothesisFocused.wrappedValue = true
        Task { @MainActor in
            proxy.scrollTo("exam.hypothesis", anchor: .center)
        }
    }

    private func reloadCatalog() {
        customPatterns = ExamCustomCatalog.entries(forKey: ExamCustomCatalog.patternsKey, defaults: .standard)
        customStructures = ExamCustomCatalog.entries(forKey: ExamCustomCatalog.structuresKey, defaults: .standard)
    }

    private func canSave(_ text: String, catalog: [String], custom: [String]) -> Bool {
        let folded = DysfunctionCatalog.fold(text)
        guard folded.count >= 2 else { return false }
        return !(catalog + custom).contains { DysfunctionCatalog.fold($0) == folded }
    }

    private var canAddSpinal: Bool {
        spinalMotion != nil
            && spinalSide != nil
            && !spinalSegment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var languageCode: String {
        locale.language.languageCode?.identifier ?? "de"
    }

    private var leadingValueKey: String {
        appointment.generalExam.leadingSystem?.titleKey ?? "exam.leadingSystem.none"
    }

    private func update(_ body: (inout GeneralExam) -> Void) {
        var exam = appointment.generalExam
        body(&exam)
        appointment.generalExam = exam
        appointment.updatedAt = Date()
    }

    private var inspectionReviewed: Binding<Bool> {
        Binding(
            get: { appointment.generalExam.inspectionReviewed },
            set: { value in update { $0.inspectionReviewed = value } }
        )
    }

    private var leadingSystem: Binding<ExamSystem?> {
        Binding(
            get: { appointment.generalExam.leadingSystem },
            set: { value in update { $0.leadingSystem = value } }
        )
    }

    private var leadingNote: Binding<String> {
        Binding(
            get: { appointment.generalExam.leadingNote },
            set: { value in update { $0.leadingNote = value } }
        )
    }

    private var timeOrder: Binding<String> {
        Binding(
            get: { appointment.generalExam.timeOrder },
            set: { value in update { $0.timeOrder = value } }
        )
    }

    private func quickTest(_ system: ExamSystem) -> Binding<String> {
        Binding(
            get: { appointment.generalExam.systems.first { $0.system == system }?.quickTest ?? "" },
            set: { value in
                update { exam in
                    guard let index = exam.systems.firstIndex(where: { $0.system == system }) else { return }
                    exam.systems[index].quickTest = value
                }
            }
        )
    }

    private func note(_ system: ExamSystem) -> Binding<String> {
        Binding(
            get: { appointment.generalExam.systems.first { $0.system == system }?.note ?? "" },
            set: { value in
                update { exam in
                    guard let index = exam.systems.firstIndex(where: { $0.system == system }) else { return }
                    exam.systems[index].note = value
                }
            }
        )
    }

    private func testSystem(_ id: UUID) -> Binding<ExamSystem?> {
        Binding(
            get: { appointment.generalExam.tests.first { $0.id == id }?.system },
            set: { value in
                update { exam in
                    guard let index = exam.tests.firstIndex(where: { $0.id == id }) else { return }
                    exam.tests[index].system = value
                }
            }
        )
    }

    private func testText(_ id: UUID, _ key: WritableKeyPath<ExamTestRow, String>) -> Binding<String> {
        Binding(
            get: { appointment.generalExam.tests.first { $0.id == id }?[keyPath: key] ?? "" },
            set: { value in
                update { exam in
                    guard let index = exam.tests.firstIndex(where: { $0.id == id }) else { return }
                    exam.tests[index][keyPath: key] = value
                }
            }
        )
    }

    private func dysfunctionSystem(_ id: UUID) -> Binding<ExamSystem?> {
        Binding(
            get: { appointment.generalExam.dysfunctions.first { $0.id == id }?.system },
            set: { value in
                update { exam in
                    guard let index = exam.dysfunctions.firstIndex(where: { $0.id == id }) else { return }
                    exam.dysfunctions[index].system = value
                }
            }
        )
    }

    private func dysfunctionText(_ id: UUID, _ key: WritableKeyPath<DysfunctionRow, String>) -> Binding<String> {
        Binding(
            get: { appointment.generalExam.dysfunctions.first { $0.id == id }?[keyPath: key] ?? "" },
            set: { value in
                update { exam in
                    guard let index = exam.dysfunctions.firstIndex(where: { $0.id == id }) else { return }
                    exam.dysfunctions[index][keyPath: key] = value
                }
            }
        )
    }
}

private enum FieldOrigin {
    case school
    case addition
}
