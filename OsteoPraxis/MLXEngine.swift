import Foundation
import HuggingFace
import MLX
import MLXHuggingFace
import MLXLLM
import MLXLMCommon
import MLXVLM
import Observation
import Tokenizers

enum MLXEngineError: Error, Equatable {
    case simulator
    case notLoaded
}

@MainActor
@Observable
final class MLXWeightStore {
    private(set) var states: [MLXCandidate: MLXWeightState]

    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        #if DEBUG
        if arguments.contains(AppModelContainer.uiTestMLXSpikeArgument) {
            states = [
                .qwen3_4b: .downloading(received: 1_150_000_000, expected: 2_300_000_000),
                .ministral3b: .downloading(received: 850_000_000, expected: 1_700_000_000)
            ]
            return
        }
        #endif
        states = Dictionary(
            uniqueKeysWithValues: MLXCandidate.allCases.map { candidate in
                (candidate, Self.scanned(candidate))
            }
        )
    }

    func state(of candidate: MLXCandidate) -> MLXWeightState {
        states[candidate] ?? .notDownloaded
    }

    func isReady(_ candidate: MLXCandidate) -> Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(AppModelContainer.uiTestMLXSpikeArgument) {
            return true
        }
        #endif
        return state(of: candidate).isReady
    }

    func download(_ candidate: MLXCandidate, channel: DistributionChannel) async {
        guard MLXDownloadGate.allows(channel: channel) else {
            states[candidate] = .failed(message: "not internal")
            return
        }
        states[candidate] = .downloading(received: 0, expected: candidate.advertisedBytes)
        do {
            let directory = try await MLXEngine.shared.download(candidate) { [weak self] received, expected in
                Task { @MainActor in
                    self?.states[candidate] = .downloading(received: received, expected: expected)
                }
            }
            let bytes = MLXHubCache.byteCount(at: directory)
            states[candidate] = .ready(bytes: bytes > 0 ? bytes : candidate.advertisedBytes)
        } catch {
            if let snapshot = MLXHubCache.snapshot(of: candidate) {
                states[candidate] = .ready(bytes: snapshot.bytes)
            } else {
                states[candidate] = .failed(message: error.localizedDescription)
            }
        }
    }

    func delete(_ candidate: MLXCandidate) {
        MLXHubCache.remove(candidate)
        if let repo = Repo.ID(rawValue: candidate.repo) {
            let directory = HubCache.default.repoDirectory(repo: repo, kind: .model)
            try? FileManager.default.removeItem(at: directory)
        }
        states[candidate] = .notDownloaded
        Task { await MLXEngine.shared.unload(candidate) }
    }

    private static func scanned(_ candidate: MLXCandidate) -> MLXWeightState {
        if let snapshot = MLXHubCache.snapshot(of: candidate) {
            return .ready(bytes: snapshot.bytes)
        }
        if let repo = Repo.ID(rawValue: candidate.repo) {
            let directory = HubCache.default.repoDirectory(repo: repo, kind: .model)
            if MLXHubCache.hasWeights(in: directory) {
                return .ready(bytes: MLXHubCache.byteCount(at: directory))
            }
        }
        return .notDownloaded
    }
}

actor MLXEngine {
    static let shared = MLXEngine()

    private var containers: [MLXCandidate: ModelContainer] = [:]

    func download(
        _ candidate: MLXCandidate,
        progress: @escaping @Sendable (Int64, Int64) -> Void
    ) async throws -> URL {
        #if targetEnvironment(simulator)
        throw MLXEngineError.simulator
        #else
        let downloader = #hubDownloader()
        let resolved = try await resolve(
            configuration: configuration(for: candidate),
            from: downloader,
            useLatest: false
        ) { report in
            let expected = report.totalUnitCount > 0
                ? report.totalUnitCount
                : candidate.advertisedBytes
            progress(report.completedUnitCount, expected)
        }
        return resolved.modelDirectory
        #endif
    }

    func ensureLoaded(_ candidate: MLXCandidate) async throws {
        if containers[candidate] != nil { return }
        #if targetEnvironment(simulator)
        throw MLXEngineError.simulator
        #else
        Memory.cacheLimit = 20 * 1024 * 1024
        containers[candidate] = try await loadContainer(candidate)
        #endif
    }

    func generate(candidate: MLXCandidate, transcript: String) async throws -> String {
        #if targetEnvironment(simulator)
        throw MLXEngineError.simulator
        #else
        try await ensureLoaded(candidate)
        guard let container = containers[candidate] else {
            throw MLXEngineError.notLoaded
        }
        let userInput = UserInput(
            chat: [
                .system(ExtractionPrompt.instructions(for: candidate.variant)),
                .user("<transcript>\n\(transcript)\n</transcript>")
            ],
            additionalContext: ["enable_thinking": false]
        )
        let lmInput = try await container.prepare(input: userInput)
        let parameters = GenerateParameters(maxTokens: 800, temperature: 0)
        let stream = try await container.generate(input: lmInput, parameters: parameters)
        var text = ""
        for await event in stream {
            if let chunk = event.chunk {
                text += chunk
            }
        }
        return text
        #endif
    }

    func unload(_ candidate: MLXCandidate) {
        containers[candidate] = nil
    }

    #if !targetEnvironment(simulator)
    private func loadContainer(_ candidate: MLXCandidate) async throws -> ModelContainer {
        switch candidate.family {
        case .llm:
            return try await LLMModelFactory.shared.loadContainer(
                from: #hubDownloader(),
                using: #huggingFaceTokenizerLoader(),
                configuration: LLMRegistry.qwen3_4b_4bit
            )
        case .vlm:
            return try await VLMModelFactory.shared.loadContainer(
                from: #hubDownloader(),
                using: #huggingFaceTokenizerLoader(),
                configuration: VLMRegistry.mistral3_3B_Instruct_4bit
            )
        }
    }

    private func configuration(for candidate: MLXCandidate) -> ModelConfiguration {
        switch candidate {
        case .qwen3_4b: LLMRegistry.qwen3_4b_4bit
        case .ministral3b: VLMRegistry.mistral3_3B_Instruct_4bit
        }
    }
    #endif
}

struct MLXAnamnesisModel: AnamnesisModelClient {
    func readiness(for locale: Locale) -> ModelReadiness { .available }

    func complete(
        transcript: String,
        locale: Locale,
        variant: ExtractionVariant
    ) async throws -> RawAnamnesis {
        guard let candidate = variant.mlxCandidate else {
            throw ExtractionFailure.unavailable
        }
        let text = try await MLXEngine.shared.generate(candidate: candidate, transcript: transcript)
        return MLXAnamnesisJSON.parse(text)
    }
}

struct RoutingAnamnesisModel: AnamnesisModelClient {
    var foundation: any AnamnesisModelClient
    var mlx: any AnamnesisModelClient

    func readiness(for locale: Locale) -> ModelReadiness {
        foundation.readiness(for: locale)
    }

    func complete(
        transcript: String,
        locale: Locale,
        variant: ExtractionVariant
    ) async throws -> RawAnamnesis {
        if variant.mlxCandidate != nil {
            return try await mlx.complete(transcript: transcript, locale: locale, variant: variant)
        }
        return try await foundation.complete(transcript: transcript, locale: locale, variant: variant)
    }
}
