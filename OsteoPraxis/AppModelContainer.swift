import Foundation
import SwiftData

@MainActor
enum AppModelContainer {
    static let uiTestFixturesArgument = "-uiTestFixtures"
    static let schema = Schema([PersistenceProbe.self, DictationTrial.self])

    static func make(inMemory: Bool) throws -> ModelContainer {
        if inMemory {
            let configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
            return try ModelContainer(for: schema, configurations: [configuration])
        }
        return try makeOnDisk(at: try defaultStoreURL())
    }

    static func makeOnDisk(at storeURL: URL) throws -> ModelContainer {
        let folder = storeURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let configuration = ModelConfiguration(
            schema: schema,
            url: storeURL,
            cloudKitDatabase: .none
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])
        try protect(directory: folder)
        return container
    }

    static func makeForAppLaunch() throws -> ModelContainer {
        let inMemory = ProcessInfo.processInfo.arguments.contains(uiTestFixturesArgument)
        return try make(inMemory: inMemory)
    }

    static func protect(directory: URL) throws {
        let manager = FileManager.default
        try manager.setAttributes(
            [.protectionKey: FileProtectionType.complete],
            ofItemAtPath: directory.path
        )
        guard let enumerator = manager.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey]
        ) else {
            return
        }
        for case let file as URL in enumerator {
            let values = try file.resourceValues(forKeys: [.isRegularFileKey])
            guard values.isRegularFile == true else { continue }
            try manager.setAttributes(
                [.protectionKey: FileProtectionType.complete],
                ofItemAtPath: file.path
            )
        }
    }

    private static func defaultStoreURL() throws -> URL {
        let base = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let folder = base.appendingPathComponent("OsteoPraxis", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("OsteoPraxis.store")
    }
}
