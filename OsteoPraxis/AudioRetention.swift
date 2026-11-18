import Foundation

protocol FileProtecting: Sendable {
    func setProtection(_ protection: FileProtectionType, at path: String) throws
    func excludeFromBackup(_ url: URL) throws
}

struct SystemFileProtection: FileProtecting {
    func setProtection(_ protection: FileProtectionType, at path: String) throws {
        try FileManager.default.setAttributes([.protectionKey: protection], ofItemAtPath: path)
    }

    func excludeFromBackup(_ url: URL) throws {
        var target = url
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try target.setResourceValues(values)
    }
}

struct RecordingFolder {
    var root: URL
    var protector: any FileProtecting
    var remove: (URL) throws -> Void

    init(
        root: URL,
        protector: any FileProtecting,
        remove: @escaping (URL) throws -> Void = { try FileManager.default.removeItem(at: $0) }
    ) {
        self.root = root
        self.protector = protector
        self.remove = remove
    }

    static func live(protector: any FileProtecting) throws -> RecordingFolder {
        let base = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let root = base
            .appendingPathComponent("OsteoPraxis", isDirectory: true)
            .appendingPathComponent("Recordings", isDirectory: true)
        return RecordingFolder(root: root, protector: protector)
    }

    func prepareRoot() throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try protector.setProtection(.complete, at: root.path)
        try protector.excludeFromBackup(root)
    }

    func newFile() throws -> URL {
        try prepareRoot()
        return root.appendingPathComponent("dictation-\(UUID().uuidString).caf")
    }

    func delete(_ url: URL) throws {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        try remove(url)
    }

    func sweep() throws {
        try prepareRoot()
        let files = try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
        for file in files where file.lastPathComponent.hasPrefix("dictation-") && file.pathExtension == "caf" {
            try? remove(file)
        }
    }
}
