import Foundation

enum StoreSchemaMark {
    static let fileName = "schema-mark.txt"
    static let current = "c03"
    static let retiredPrefix = "c02-dropped-"

    enum Result: Equatable, Sendable {
        case ready
        case droppedPreviousStore
    }

    static func prepare(storeURL: URL) throws -> Result {
        let folder = storeURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let mark = folder.appendingPathComponent(fileName)
        let storeExists = FileManager.default.fileExists(atPath: storeURL.path)
        let marked = FileManager.default.fileExists(atPath: mark.path)
        if storeExists, !marked {
            try retire(storeURL)
            try Data(current.utf8).write(to: mark, options: .atomic)
            return .droppedPreviousStore
        }
        if !marked {
            try Data(current.utf8).write(to: mark, options: .atomic)
        }
        return .ready
    }

    private static func retire(_ storeURL: URL) throws {
        let folder = storeURL.deletingLastPathComponent()
        let retired = folder.appendingPathComponent("\(retiredPrefix)\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: retired, withIntermediateDirectories: true)
        for suffix in ["", "-wal", "-shm"] {
            let file = URL(fileURLWithPath: storeURL.path + suffix)
            guard FileManager.default.fileExists(atPath: file.path) else { continue }
            try FileManager.default.moveItem(at: file, to: retired.appendingPathComponent(file.lastPathComponent))
        }
    }
}
