import Foundation

enum LocalFileProtection {
    static let level = FileProtectionType.complete

    static func apply(atPath path: String, fileManager: FileManager = .default) throws {
        try fileManager.setAttributes([.protectionKey: level], ofItemAtPath: path)
    }
}

enum AudioRetention {
    static func apply(at url: URL, keep: Bool, fileManager: FileManager = .default) throws {
        guard fileManager.fileExists(atPath: url.path) else { return }
        if keep {
            try LocalFileProtection.apply(atPath: url.path, fileManager: fileManager)
            return
        }
        try fileManager.removeItem(at: url)
    }
}
