import SwiftData
import SwiftUI
import UIKit

private struct MarkButton: View {
    var field: AnamnesisField
    var mark: FieldMark
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if selected {
                    Image(systemName: "checkmark")
                        .accessibilityHidden(true)
                }
                Text(LocalizedStringKey(mark.titleKey))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .tint(selected ? Color.accentColor : Color.secondary)
        .accessibilityIdentifier("rating.\(field.rawValue).\(mark.rawValue)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct DictationTestView: View {
    @Bindable var session: DictationSession
    @Bindable var lock: AppLock
    var gate: DistributionGate
    var onClose: (() -> Void)? = nil
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DictationTrial.createdAt, order: .reverse) private var trials: [DictationTrial]
    @State private var showSpike = false

    private var showsTestTools: Bool {
        gate.channel == .`internal`
    }

    var body: some View {
        NavigationSplitView {
            trialList
        } detail: {
            detail
        }
        .navigationSplitViewStyle(.balanced)
        .task { await session.refresh() }
        .onChange(of: session.locale) { _, _ in
            Task { await session.refresh() }
        }
    }

    private var trialList: some View {
        List {
            Section {
                Text("trial.fictional")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("trial.exportNote")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if trials.isEmpty {
                Text("trial.empty")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("trial.empty")
            } else {
                ForEach(trials) { trial in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(trial.createdAt, format: .dateTime.day().month().year().hour().minute())
                            .font(.headline)
                        Text(trial.transcript)
                            .font(.body)
                            .lineLimit(2)
                        HStack(spacing: 12) {
                            countLabel("rating.right", trial.rightCount)
                            countLabel("rating.wrong", trial.wrongCount)
                            countLabel("rating.missing", trial.missingCount)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("trial.row")
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button("trial.delete", role: .destructive) {
                            delete(trial)
                        }
                        .accessibilityIdentifier("trial.delete")
                    }
                }
            }
        }
        .navigationTitle(Text("trial.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                exportLink
            }
        }
    }

    private var detail: some View {
        Group {
            if session.phase == .rating, let draft = session.ratingDraft {
                rating(draft)
            } else {
                idleDetail
            }
        }
        .toolbar {
            if let onClose {
                ToolbarItem(placement: .primaryAction) {
                    Button("practice.closeDictation", action: onClose)
                        .accessibilityIdentifier("practice.closeDictation")
                }
            }
        }
    }

    @ViewBuilder
    private var idleDetail: some View {
        if showsTestTools && showSpike {
            ExtractionSpikeView(client: SpikeComposition.makeClient(), channel: gate.channel) {
                showSpike = false
            }
        } else {
            testSetDetail
        }
    }

    @ViewBuilder
    private var testSetDetail: some View {
        switch session.testSetScreen {
        case .free:
            dictation
        case .list:
            testSetList
        case .sentence:
            sentenceDictation
        }
    }

    private var dictation: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("trial.fictional")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("dictation.boundary")
                    .font(.callout)
                if showsTestTools {
                    Button("testset.open") {
                        session.showTestSetList()
                    }
                    .buttonStyle(.bordered)
                    .disabled(!session.allowsTestSetNavigation)
                    .accessibilityIdentifier("testset.open")
                    Button("spike.open") {
                        showSpike = true
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("spike.open")
                }
                availability
                localePicker
                Picker("lock.timeout", selection: $lock.timeout) {
                    ForEach(LockTimeout.allCases) { item in
                        Text(LocalizedStringKey(item.titleKey)).tag(item)
                    }
                }
                .accessibilityIdentifier("lock.timeout")
                controls
            }
            .frame(maxWidth: 720, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .navigationTitle(Text("dictation.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var testSetList: some View {
        List {
            ForEach(DictationTestSet.sentences) { sentence in
                Button {
                    session.selectTestSentence(sentence.id)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(verbatim: sentence.id)
                                .font(.headline)
                            Text(LocalizedStringKey(sentence.cohort.titleKey))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Text(verbatim: sentence.text)
                            .font(.body)
                            .multilineTextAlignment(.leading)
                            .lineLimit(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("testset.sentence.\(sentence.id)")
            }
        }
        .accessibilityIdentifier("testset.list")
        .navigationTitle(Text("testset.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { testSetBack { session.backFromList() } }
    }

    private var sentenceDictation: some View {
        let sentence = session.selectedTestSentenceID.flatMap(DictationTestSet.sentence(id:))
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("testset.readAloud")
                    .font(.headline)
                Text(verbatim: sentence?.text ?? "")
                    .font(.title3)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("testset.prompt")
                availability
                localePicker
                controls
            }
            .frame(maxWidth: 720, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .navigationTitle(Text("testset.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { testSetBack { session.backFromSentence() } }
    }

    private var localePicker: some View {
        Picker("dictation.locale", selection: $session.locale) {
            ForEach(DictationLocale.allCases) { item in
                Text(LocalizedStringKey(item.titleKey)).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .disabled(!session.phase.allowsLocaleChange)
        .accessibilityIdentifier("dictation.locale")
    }

    @ToolbarContentBuilder
    private func testSetBack(_ action: @escaping () -> Void) -> some ToolbarContent {
        if session.allowsTestSetNavigation {
            ToolbarItem(placement: .cancellationAction) {
                Button("testset.back", action: action)
                    .accessibilityIdentifier("testset.back")
            }
        }
    }

    @ViewBuilder
    private var availability: some View {
        let keys = PipelineMessages.keys(for: session.status)
        if !keys.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(keys, id: \.self) { key in
                    Text(LocalizedStringKey(key))
                        .accessibilityIdentifier(key)
                }
            }
            .font(.body)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    @ViewBuilder
    private var controls: some View {
        switch session.phase {
        case .preparing, .recording:
            Button {
                session.stopRecording()
            } label: {
                Label("dictation.stop", systemImage: "stop.fill")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .disabled(session.phase == .preparing)
            .accessibilityIdentifier("dictation.stop")
            cancelButton
        case .transcribing:
            ProgressView("dictation.working")
                .accessibilityIdentifier("dictation.working")
            cancelButton
        case .extracting:
            ProgressView("dictation.extracting")
                .accessibilityIdentifier("dictation.extracting")
            cancelButton
        case .downloadingSpeech:
            if let fraction = session.downloadFraction {
                ProgressView("availability.download", value: fraction)
                    .accessibilityIdentifier("availability.download.progress")
            } else {
                ProgressView("availability.download")
            }
            cancelButton
        case .failed(let failure):
            VStack(alignment: .leading, spacing: 12) {
                Text(LocalizedStringKey(failure.messageKey))
                    .accessibilityIdentifier(failure.messageKey)
                if failure == .microphoneDenied {
                    Button("failure.openSettings") {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                        UIApplication.shared.open(url)
                    }
                    .accessibilityIdentifier("failure.openSettings")
                }
                Button("failure.dismiss") {
                    session.dismissFailure()
                }
                .accessibilityIdentifier("failure.dismiss")
            }
        case .idle, .rating:
            if session.status.speech == .assetNotDownloaded {
                Button("availability.download") {
                    Task { await session.downloadSpeech() }
                }
                .accessibilityIdentifier("availability.download")
            }
            if session.status.canRecord {
                Button {
                    Task { await session.startRecording() }
                } label: {
                    Label("dictation.record", systemImage: "mic.fill")
                        .font(.title2)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .accessibilityIdentifier("dictation.record")
            }
        }
    }

    private var cancelButton: some View {
        Button("dictation.cancel") {
            session.cancel()
        }
        .accessibilityIdentifier("dictation.cancel")
    }

    private func rating(_ draft: TrialDraft) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 24) {
                transcriptColumn(draft)
                fieldsColumn(draft)
            }
            VStack(alignment: .leading, spacing: 24) {
                transcriptColumn(draft)
                    .frame(maxHeight: 240)
                fieldsColumn(draft)
            }
        }
        .padding(24)
        .navigationTitle(Text("rating.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("rating.discard") {
                    session.discard()
                }
                .accessibilityIdentifier("rating.discard")
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("rating.finish") {
                    session.finish(in: modelContext)
                }
                .disabled(!RatingLogic.canFinish(draft))
                .accessibilityIdentifier("rating.finish")
            }
        }
    }

    private func transcriptColumn(_ draft: TrialDraft) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("rating.transcript")
                .font(.headline)
            ScrollView {
                Text(draft.transcript)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func fieldsColumn(_ draft: TrialDraft) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("rating.fields")
                    .font(.headline)
                Text("rating.hint")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                if !draft.testSentenceID.isEmpty {
                    extractionStatus(draft)
                }
                if draft.audioCleanupFailed {
                    Text("failure.audioCleanup")
                        .accessibilityIdentifier("failure.audioCleanup")
                }
                if draft.extractionStatus == .failed {
                    let key = ExtractionErrorKind(rawValue: draft.extractionDetail)?.messageKey
                        ?? ExtractionErrorKind.other.messageKey
                    Text(LocalizedStringKey(key))
                        .accessibilityIdentifier(key)
                }
                if draft.extractionStatus == .skipped {
                    Text("failure.extraction.skipped")
                        .accessibilityIdentifier("failure.extraction.skipped")
                }
                ForEach(PipelineMessages.keys(for: session.status), id: \.self) { key in
                    Text(LocalizedStringKey(key))
                        .font(.callout)
                        .accessibilityIdentifier(key)
                }
                ForEach(AnamnesisField.allCases) { field in
                    fieldCard(field, draft: draft)
                }
            }
        }
        .accessibilityIdentifier("rating.fields.scroll")
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func extractionStatus(_ draft: TrialDraft) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("testset.extractionStatus")
                .font(.headline)
            Text(verbatim: draft.extractionStatus.rawValue)
                .font(.body)
            Text("testset.extractionDetail")
                .font(.headline)
            Text(verbatim: draft.extractionDetail)
                .font(.body)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("testset.extractionStatus")
    }

    private func fieldCard(_ field: AnamnesisField, draft: TrialDraft) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LocalizedStringKey(field.titleKey))
                .font(.headline)
            let shown = VisibleExtraction.text(field: field, fields: draft.fields, proposals: draft.proposals)
            if !draft.testSentenceID.isEmpty,
               let sentence = DictationTestSet.sentence(id: draft.testSentenceID) {
                comparison(field, expected: sentence.expected, actual: shown, state: draft.matchStates[field])
            } else if let shown, !shown.isEmpty {
                Text(shown)
                    .accessibilityIdentifier("rating.\(field.rawValue).value")
            } else {
                Text("field.empty")
                    .foregroundStyle(.secondary)
            }
            if VisibleExtraction.needsCorrection(field: field, fields: draft.fields, proposals: draft.proposals) {
                Text("appointment.painNeedsCorrection")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("rating.painNeedsCorrection")
            }
            HStack(spacing: 8) {
                ForEach(FieldMark.allCases) { mark in
                    MarkButton(field: field, mark: mark, selected: draft.marks[field] == mark) {
                        session.setMark(field, mark)
                    }
                }
            }
            if draft.marks[field] == .wrong || draft.marks[field] == .missing {
                TextField("rating.correction", text: correction(for: field))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("rating.\(field.rawValue).correction")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
    }

    private func comparison(
        _ field: AnamnesisField,
        expected: ExpectedAnamnesis,
        actual: String?,
        state: FieldMatchState?
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 16) {
                slot("testset.soll", expected.text(for: field), identifier: "testset.soll.\(field.rawValue)")
                slot("testset.ist", actual, identifier: "testset.ist.\(field.rawValue)")
            }
            if let state {
                Text(LocalizedStringKey(state.titleKey))
                    .font(.subheadline.weight(.semibold))
                    .accessibilityIdentifier("testset.match.\(field.rawValue)")
            }
        }
    }

    private func slot(_ titleKey: String, _ value: String?, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(LocalizedStringKey(titleKey))
                .font(.caption)
                .foregroundStyle(.secondary)
            if let value, !value.isEmpty {
                Text(verbatim: value)
                    .accessibilityIdentifier(identifier)
            } else {
                Text("field.empty")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier(identifier)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func correction(for field: AnamnesisField) -> Binding<String> {
        Binding(
            get: { session.correctionBinding(for: field) },
            set: { session.setCorrection(field, $0) }
        )
    }

    private var exportLink: some View {
        ShareLink(
            item: TrialCSVDocument(csv: TrialCSV.render(trials.map(TrialExportRow.init))),
            preview: SharePreview(Text("trial.export"))
        ) {
            Label("trial.export", systemImage: "square.and.arrow.up")
        }
        .accessibilityIdentifier("trial.export")
    }

    private func countLabel(_ key: String, _ count: Int) -> some View {
        HStack(spacing: 4) {
            Text(LocalizedStringKey(key))
            Text(verbatim: String(count))
        }
    }

    private func delete(_ trial: DictationTrial) {
        modelContext.delete(trial)
        try? modelContext.save()
    }
}
