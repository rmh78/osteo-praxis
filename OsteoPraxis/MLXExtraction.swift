import Darwin
import Foundation

enum MLXModelFamily: String, Sendable {
    case llm
    case vlm
}

enum MLXCandidate: String, CaseIterable, Identifiable, Sendable {
    case qwen3_4b = "C-qwen3-4b"
    case ministral3b = "C-ministral-3b"

    var id: String { rawValue }

    var variant: ExtractionVariant { ExtractionVariant(rawValue: rawValue)! }

    var repo: String {
        switch self {
        case .qwen3_4b: "mlx-community/Qwen3-4B-4bit"
        case .ministral3b: "mlx-community/Ministral-3-3B-Instruct-2512-4bit"
        }
    }

    var family: MLXModelFamily {
        switch self {
        case .qwen3_4b: .llm
        case .ministral3b: .vlm
        }
    }

    var advertisedBytes: Int64 {
        switch self {
        case .qwen3_4b: 2_300_000_000
        case .ministral3b: 1_700_000_000
        }
    }

    var titleKey: String {
        switch self {
        case .qwen3_4b: "spike.variant.qwen"
        case .ministral3b: "spike.variant.ministral"
        }
    }
}

enum MLXWeightState: Equatable, Sendable {
    case notDownloaded
    case downloading(received: Int64, expected: Int64)
    case ready(bytes: Int64)
    case failed(message: String)

    var isReady: Bool {
        if case .ready = self { return true }
        return false
    }
}

enum MLXDownloadGate {
    static func allows(channel: DistributionChannel) -> Bool {
        channel == .`internal`
    }
}

enum SpikeSelection {
    static func runtimeVariants(ready: (MLXCandidate) -> Bool) -> [ExtractionVariant] {
        ExtractionVariant.foundation + MLXCandidate.allCases.filter(ready).map(\.variant)
    }
}

enum ProcessFootprint {
    static func bytes() -> Int64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size
        )
        let status = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { rebound in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), rebound, &count)
            }
        }
        guard status == KERN_SUCCESS else { return 0 }
        return Int64(info.phys_footprint)
    }
}

struct SpikeVariantMetrics: Equatable, Sendable, Identifiable {
    var variant: ExtractionVariant
    var meanLatencySeconds: Double
    var p95LatencySeconds: Double
    var peakFootprintBytes: Int64
    var loadSeconds: Double

    var id: String { variant.rawValue }
}

enum SpikeMetrics {
    static func make(
        rows: [SpikeRow],
        loadSeconds: [ExtractionVariant: Double],
        peaks: [ExtractionVariant: Int64]
    ) -> [SpikeVariantMetrics] {
        let variants = ExtractionVariant.allCases.filter { variant in
            rows.contains { $0.variant == variant }
        }
        return variants.map { variant in
            let latencies = rows.filter { $0.variant == variant }.map(\.latency)
            return SpikeVariantMetrics(
                variant: variant,
                meanLatencySeconds: mean(latencies),
                p95LatencySeconds: p95(latencies),
                peakFootprintBytes: peaks[variant] ?? 0,
                loadSeconds: loadSeconds[variant] ?? 0
            )
        }
    }

    static func mean(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }

    static func p95(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        let index = max(0, Int((Double(sorted.count) * 0.95).rounded(.up)) - 1)
        return sorted[index]
    }
}

enum MLXAnamnesisJSON {
    static func parse(_ text: String) -> RawAnamnesis {
        let stripped = stripFences(stripThink(text))
        guard let object = outermostObject(stripped),
              let data = object.data(using: .utf8),
              let payload = try? JSONDecoder().decode(Payload.self, from: data)
        else {
            return RawAnamnesis()
        }
        return RawAnamnesis(
            chiefComplaint: slot(payload.chiefComplaint, payload.chiefComplaintQuote),
            sinceWhen: slot(payload.sinceWhen, payload.sinceWhenQuote),
            trigger: slot(payload.trigger, payload.triggerQuote),
            localisation: slot(payload.localisation, payload.localisationQuote),
            painIntensity: RawSlot(
                value: payload.painIntensity.int.map(String.init) ?? "",
                quote: payload.painIntensityQuote ?? ""
            ),
            character: slot(payload.character, payload.characterQuote),
            aggravatingFactors: slot(payload.aggravatingFactors, payload.aggravatingFactorsQuote),
            relievingFactors: slot(payload.relievingFactors, payload.relievingFactorsQuote)
        )
    }

    private static func slot(_ value: String?, _ quote: String?) -> RawSlot {
        RawSlot(value: value ?? "", quote: quote ?? "")
    }

    static func stripThink(_ text: String) -> String {
        text.replacingOccurrences(
            of: #"<think>[\s\S]*?</think>"#,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
    }

    static func stripFences(_ text: String) -> String {
        var result = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if result.hasPrefix("```") {
            if let newline = result.firstIndex(of: "\n") {
                result = String(result[result.index(after: newline)...])
            }
            result = result.trimmingCharacters(in: .whitespacesAndNewlines)
            if result.hasSuffix("```") {
                result = String(result.dropLast(3))
            }
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func outermostObject(_ text: String) -> String? {
        guard let start = text.firstIndex(of: "{") else { return nil }
        var depth = 0
        var inString = false
        var escape = false
        var index = start
        while index < text.endIndex {
            let character = text[index]
            if inString {
                if escape {
                    escape = false
                } else if character == "\\" {
                    escape = true
                } else if character == "\"" {
                    inString = false
                }
            } else if character == "\"" {
                inString = true
            } else if character == "{" {
                depth += 1
            } else if character == "}" {
                depth -= 1
                if depth == 0 {
                    return String(text[start...index])
                }
            }
            index = text.index(after: index)
        }
        return nil
    }

    private struct Payload: Decodable {
        var chiefComplaint: String?
        var chiefComplaintQuote: String?
        var sinceWhen: String?
        var sinceWhenQuote: String?
        var trigger: String?
        var triggerQuote: String?
        var localisation: String?
        var localisationQuote: String?
        var painIntensity: FlexibleInt = .none
        var painIntensityQuote: String?
        var character: String?
        var characterQuote: String?
        var aggravatingFactors: String?
        var aggravatingFactorsQuote: String?
        var relievingFactors: String?
        var relievingFactorsQuote: String?
    }

    private enum FlexibleInt: Decodable {
        case value(Int)
        case none

        var int: Int? {
            if case .value(let value) = self { return value }
            return nil
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if container.decodeNil() {
                self = .none
                return
            }
            if let value = try? container.decode(Int.self) {
                self = .value(value)
                return
            }
            if let text = try? container.decode(String.self), let value = Int(text) {
                self = .value(value)
                return
            }
            self = .none
        }
    }
}

enum MLXHubCache {
    static func directories(for candidate: MLXCandidate) -> [URL] {
        let name = "models--" + candidate.repo.replacingOccurrences(of: "/", with: "--")
        var roots: [URL] = []
        if let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first {
            roots.append(caches.appendingPathComponent("huggingface/hub/\(name)", isDirectory: true))
        }
        let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        roots.append(home.appendingPathComponent(".cache/huggingface/hub/\(name)", isDirectory: true))
        if let support = try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: false
        ) {
            roots.append(support.appendingPathComponent("huggingface/hub/\(name)", isDirectory: true))
        }
        return roots
    }

    static func snapshot(of candidate: MLXCandidate) -> (url: URL, bytes: Int64)? {
        let manager = FileManager.default
        for directory in directories(for: candidate) {
            guard manager.fileExists(atPath: directory.path) else { continue }
            if hasWeights(in: directory) {
                return (directory, byteCount(at: directory))
            }
        }
        return nil
    }

    static func hasWeights(in directory: URL) -> Bool {
        let manager = FileManager.default
        guard let enumerator = manager.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey]
        ) else {
            return false
        }
        for case let file as URL in enumerator where file.pathExtension == "safetensors" {
            return true
        }
        return false
    }

    static func byteCount(at directory: URL) -> Int64 {
        let manager = FileManager.default
        guard let enumerator = manager.enumerator(
            at: directory,
            includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey]
        ) else {
            return 0
        }
        var total: Int64 = 0
        for case let file as URL in enumerator {
            let values = try? file.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
            guard values?.isRegularFile == true else { continue }
            total += Int64(values?.fileSize ?? 0)
        }
        return total
    }

    static func remove(_ candidate: MLXCandidate) {
        let manager = FileManager.default
        for directory in directories(for: candidate) where manager.fileExists(atPath: directory.path) {
            try? manager.removeItem(at: directory)
        }
    }
}
