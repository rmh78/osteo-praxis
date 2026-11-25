import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

struct ExtractionSpikeView: View {
    var client: any AnamnesisModelClient
    var onClose: () -> Void
    @State private var readiness: ModelReadiness = .checking
    @State private var report: SpikeReport?
    @State private var running = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                Text(verbatim: readiness.spikeLabel)
                    .font(.headline)
                    .accessibilityIdentifier("spike.availability")
                Toggle("spike.usePrevious", isOn: Binding(
                    get: { ExtractionChoice.usePreviousPrompt },
                    set: { ExtractionChoice.usePreviousPrompt = $0 }
                ))
                .accessibilityIdentifier("spike.usePrevious")
                Button("spike.run") {
                    Task { await run() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(running)
                .accessibilityIdentifier("spike.run")
                if running {
                    ProgressView("spike.running")
                }
                if let report {
                    summary(report)
                    ForEach(report.rows) { row in
                        rowCard(row)
                    }
                }
            }
            .frame(maxWidth: 760, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .navigationTitle(Text("spike.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("testset.back", action: onClose)
                    .accessibilityIdentifier("spike.back")
            }
            if let report {
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(
                        item: SpikeCSVDocument(csv: SpikeCSV.render(report)),
                        preview: SharePreview(Text("spike.export"))
                    ) {
                        Label("spike.export", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("spike.export")
                }
            }
        }
        .task {
            readiness = client.readiness(for: Locale(identifier: "de-DE"))
        }
    }

    private func summary(_ report: SpikeReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("spike.summary")
                .font(.headline)
            ForEach(report.summaries) { item in
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(LocalizedStringKey(item.cohort.titleKey))
                    Text(verbatim: "\(item.variant.rawValue) \(item.passes)/\(item.fields)")
                    Text("spike.dropped")
                    Text(verbatim: String(item.dropped))
                }
                .font(.body)
                .accessibilityIdentifier("spike.summary.\(item.cohort.rawValue).\(item.variant.rawValue)")
            }
            ForEach(report.metrics) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: item.variant.rawValue)
                        .font(.subheadline.weight(.semibold))
                    metricLine("spike.metric.meanLatency", TrialCSV.seconds(item.meanLatencySeconds) + "s", item, "meanLatency")
                    metricLine("spike.metric.p95Latency", TrialCSV.seconds(item.p95LatencySeconds) + "s", item, "p95Latency")
                    metricLine("spike.metric.peakMemory", byteText(item.peakFootprintBytes), item, "peakMemory")
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("spike.summary")
    }

    private func metricLine(
        _ key: String,
        _ value: String,
        _ item: SpikeVariantMetrics,
        _ name: String
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(LocalizedStringKey(key))
            Text(verbatim: value)
        }
        .font(.caption)
        .accessibilityIdentifier("spike.metric.\(name).\(item.variant.rawValue)")
    }

    private func rowCard(_ row: SpikeRow) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: "\(row.sentenceID) \(row.variant.rawValue)")
                .font(.headline)
            Text(verbatim: "\(row.readiness) \(TrialCSV.seconds(row.latency))s")
                .font(.caption)
                .foregroundStyle(.secondary)
            let expected = DictationTestSet.sentence(id: row.sentenceID)?.expected
            ForEach(AnamnesisField.allCases) { field in
                VStack(alignment: .leading, spacing: 2) {
                    Text(LocalizedStringKey(field.titleKey))
                        .font(.subheadline.weight(.semibold))
                    labeled("testset.soll", expected?.text(for: field) ?? "")
                    labeled("testset.ist", row.outcome.fields.text(for: field) ?? "")
                    labeled("spike.raw", row.raw.slot(for: field).value)
                    if let state = row.matchStates[field] {
                        Text(LocalizedStringKey(state.titleKey))
                            .font(.caption)
                            .accessibilityIdentifier(
                                "spike.match.\(row.sentenceID).\(row.variant.rawValue).\(field.rawValue)"
                            )
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
    }

    private func labeled(_ key: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(LocalizedStringKey(key))
                .font(.caption)
                .foregroundStyle(.secondary)
            if value.isEmpty {
                Text("field.empty")
                    .font(.body)
                    .foregroundStyle(.secondary)
            } else {
                Text(verbatim: value)
                    .font(.body)
            }
        }
    }

    private func byteText(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }

    private func run() async {
        running = true
        report = await SpikeRunner.run(client: client)
        readiness = client.readiness(for: Locale(identifier: "de-DE"))
        running = false
    }
}

struct SpikeCSVDocument: Transferable {
    var csv: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { document in
            Data(document.csv.utf8)
        }
        .suggestedFileName("extraction-spike.csv")
    }
}
