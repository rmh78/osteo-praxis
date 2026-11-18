import AVFoundation
import Foundation
import Speech

struct OnDeviceSpeech: SpeechTranscribing {
    func readiness(for locale: Locale) async -> SpeechReadiness {
        guard SpeechTranscriber.isAvailable else { return .unsupported }
        guard let matched = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
            return .unsupported
        }
        let module = SpeechTranscriber(locale: matched, preset: .transcription)
        switch await AssetInventory.status(forModules: [module]) {
        case .installed:
            return .ready
        case .downloading, .supported:
            return .assetNotDownloaded
        case .unsupported:
            return .unsupported
        @unknown default:
            return .unsupported
        }
    }

    func downloadAsset(for locale: Locale, fraction: FractionBox) async throws {
        guard let matched = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
            throw SpeechPipelineError.localeNotSupported
        }
        try await reserve(matched)
        let module = SpeechTranscriber(locale: matched, preset: .transcription)
        let modules: [any SpeechModule] = [module]
        guard let request = try await AssetInventory.assetInstallationRequest(supporting: modules) else {
            return
        }
        let progress = request.progress
        let watch = Task {
            while !Task.isCancelled {
                fraction.set(progress.fractionCompleted)
                try? await Task.sleep(for: .milliseconds(150))
            }
        }
        defer { watch.cancel() }
        try await request.downloadAndInstall()
        fraction.set(1)
    }

    func transcribe(url: URL?, locale: Locale) async throws -> String {
        guard let url else { throw SpeechPipelineError.missingAudio }
        guard let matched = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
            throw SpeechPipelineError.localeNotSupported
        }
        let transcriber = SpeechTranscriber(locale: matched, preset: .transcription)
        let modules: [any SpeechModule] = [transcriber]
        let asset = AVURLAsset(url: url)
        let provider = try await AssetInputSequenceProvider.provider(from: asset, compatibleWith: modules)
        let inputs = provider.analyzerInputs
        let analyzer = SpeechAnalyzer(modules: modules)
        return try await withThrowingTaskGroup(of: String?.self) { group in
            group.addTask {
                let lastAudioTime = try await analyzer.analyzeSequence(inputs)
                if let lastAudioTime {
                    try await analyzer.finalizeAndFinish(through: lastAudioTime)
                } else {
                    await analyzer.cancelAndFinishNow()
                }
                return nil
            }
            group.addTask {
                var text = AttributedString()
                for try await result in transcriber.results {
                    text.append(result.text)
                }
                return String(text.characters).trimmingCharacters(in: .whitespacesAndNewlines)
            }
            var transcript = ""
            for try await part in group {
                if let part {
                    transcript = part
                }
            }
            return transcript
        }
    }

    private func reserve(_ locale: Locale) async throws {
        let reserved = await AssetInventory.reservedLocales
        if reserved.contains(where: { sameLanguage($0, locale) }) {
            return
        }
        if reserved.count >= AssetInventory.maximumReservedLocales {
            for existing in reserved where !sameLanguage(existing, locale) {
                _ = await AssetInventory.release(reservedLocale: existing)
                break
            }
        }
        _ = try await AssetInventory.reserve(locale: locale)
    }

    private func sameLanguage(_ lhs: Locale, _ rhs: Locale) -> Bool {
        lhs.language.languageCode == rhs.language.languageCode && lhs.region == rhs.region
    }
}
