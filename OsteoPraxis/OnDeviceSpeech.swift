import AVFoundation
import Foundation
import Speech

struct OnDeviceSpeech: SpeechTranscribing {
    func readiness(for locale: Locale) async -> SpeechReadiness {
        guard SpeechTranscriber.isAvailable else { return .unsupported }
        guard let matched = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
            return .unsupported
        }
        let installed = await SpeechTranscriber.installedLocales
        let ready = installed.contains { candidate in
            candidate.language.languageCode == matched.language.languageCode && candidate.region == matched.region
        }
        return ready ? .ready : .assetNotDownloaded
    }

    func downloadAsset(for locale: Locale) async throws {
        guard let matched = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
            throw SpeechPipelineError.localeNotSupported
        }
        let module = SpeechTranscriber(locale: matched, preset: .transcription)
        let modules: [any SpeechModule] = [module]
        if let request = try await AssetInventory.assetInstallationRequest(supporting: modules) {
            try await request.downloadAndInstall()
        }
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
}
