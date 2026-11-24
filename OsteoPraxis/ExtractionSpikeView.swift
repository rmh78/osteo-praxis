import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

struct ExtractionSpikeView: View {
    var client: any AnamnesisModelClient
    var channel: DistributionChannel
    var onClose: () -> Void
    @State private var readiness: ModelReadiness = .checking
    @State private var report: SpikeReport?
    @State private var running = false
    @State private var weights = MLXWeightStore()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(verbatim: readiness.spikeLabel)
                    .font(.headline)
                    .accessibilityIdentifier("spike.availability")
                Toggle("spike.usePrevious", isOn: Binding(
                    get: { ExtractionChoice.usePreviousPrompt },
                    set: { ExtractionChoice.usePreviousPrompt = $0 }
                ))
                .accessibilityIdentifier("spike.usePrevious")
                mlxSection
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

    private var mlxSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("spike.mlx.section")
                .font(.headline)
            #if targetEnvironment(simulator)
            Text("spike.mlx.simulator")
                .font(.callout)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("spike.mlx.simulator")
            #endif
            ForEach(MLXCandidate.allCases) { candidate in
                candidateCard(candidate)
            }
        }
        .accessibilityIdentifier("spike.mlx.section")
    }

    private func candidateCard(_ candidate: MLXCandidate) -> some View {
        let state = weights.state(of: candidate)
        return VStack(alignment: .leading, spacing: 8) {
            Text(LocalizedStringKey(candidate.titleKey))
                .font(.subheadline.weight(.semibold))
            Text(verbatim: candidate.rawValue)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
            stateLabel(candidate, state)
            HStack {
                Button("spike.mlx.download") {
                    Task { await weights.download(candidate, channel: channel) }
                }
                .disabled(!MLXDownloadGate.allows(channel: channel) || running)
                .accessibilityIdentifier("spike.mlx.\(candidate.rawValue).download")
                if state.isReady {
                    Button("spike.mlx.delete", role: .destructive) {
                        weights.delete(candidate)
                    }
                    .accessibilityIdentifier("spike.mlx.\(candidate.rawValue).delete")
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityIdentifier("spike.mlx.\(candidate.rawValue)")
    }

    @ViewBuilder
    private func stateLabel(_ candidate: MLXCandidate, _ state: MLXWeightState) -> some View {
        switch state {
        case .notDownloaded:
            Text("spike.mlx.notDownloaded")
            Text("spike.mlx.size")
            Text(verbatim: byteText(candidate.advertisedBytes))
                .accessibilityIdentifier("spike.mlx.\(candidate.rawValue).size")
        case .downloading(let received, let expected):
            let fraction = expected > 0 ? Double(received) / Double(expected) : 0
            ProgressView(value: fraction)
            Text("spike.mlx.progress")
            Text(verbatim: "\(Int((fraction * 100).rounded()))% \(byteText(received)) / \(byteText(expected))")
                .accessibilityIdentifier("spike.mlx.\(candidate.rawValue).progress")
        case .ready(let bytes):
            Text("spike.mlx.ready")
            Text(verbatim: byteText(bytes))
                .accessibilityIdentifier("spike.mlx.\(candidate.rawValue).ready")
        case .failed(let message):
            Text("spike.mlx.failed")
            Text(verbatim: message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("spike.mlx.\(candidate.rawValue).failed")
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
                    metricLine("spike.metric.loadTime", TrialCSV.seconds(item.loadSeconds) + "s", item, "loadTime")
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
        let variants = SpikeSelection.runtimeVariants { weights.isReady($0) }
        var loadSeconds: [ExtractionVariant: Double] = [:]
        var peaks: [ExtractionVariant: Int64] = [:]
        let skipLoad: Bool = {
            #if DEBUG
            ProcessInfo.processInfo.arguments.contains(AppModelContainer.uiTestFixturesArgument)
            #else
            false
            #endif
        }()
        if !skipLoad {
            for variant in variants {
                guard let candidate = variant.mlxCandidate else { continue }
                peaks[variant] = ProcessFootprint.bytes()
                let started = ContinuousClock.now
                _ = try? await MLXEngine.shared.ensureLoaded(candidate)
                loadSeconds[variant] = Elapsed.seconds(since: started)
                peaks[variant] = max(peaks[variant] ?? 0, ProcessFootprint.bytes())
            }
        }
        report = await SpikeRunner.run(
            client: client,
            variants: variants,
            loadSeconds: loadSeconds,
            initialPeaks: peaks
        )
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
