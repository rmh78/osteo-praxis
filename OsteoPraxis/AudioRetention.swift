import Foundation

enum AudioRetention {
    static func apply(at url: URL, keep: Bool, fileManager: FileManager = .default) throws {
        guard fileManager.fileExists(atPath: url.path) else { return }
        if keep {
            try fileManager.setAttributes(
                [.protectionKey: FileProtectionType.complete],
                ofItemAtPath: url.path
            )
            return
        }
        try fileManager.removeItem(at: url)
    }
}
