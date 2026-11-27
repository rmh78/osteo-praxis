import Foundation
import os
import SwiftData

@MainActor
enum AppModelContainer {
    static let uiTestFixturesArgument = "-uiTestFixtures"
    static let schema = Schema([
        PersistenceProbe.self,
        DictationTrial.self,
        Patient.self,
        Appointment.self
    ])
    private static let log = Logger(subsystem: "com.rmh78.osteopraxis", category: "store")

    static func make(inMemory: Bool, protector: any FileProtecting = SystemFileProtection()) throws -> ModelContainer {
        if inMemory {
            let configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
            return try ModelContainer(for: schema, configurations: [configuration])
        }
        return try makeOnDisk(at: try defaultStoreURL(), protector: protector)
    }

    static func makeOnDisk(at storeURL: URL, protector: any FileProtecting = SystemFileProtection()) throws -> ModelContainer {
        let folder = storeURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        _ = try StoreSchemaMark.prepare(storeURL: storeURL)
        try protector.setProtection(.complete, at: folder.path)
        try protector.excludeFromBackup(folder)
        let configuration = ModelConfiguration(
            schema: schema,
            url: storeURL,
            cloudKitDatabase: .none
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])
        seal(directory: folder, protector: protector)
        return container
    }

    static func makeForAppLaunch(protector: any FileProtecting = SystemFileProtection()) throws -> ModelContainer {
        #if DEBUG
        let inMemory = ProcessInfo.processInfo.arguments.contains(uiTestFixturesArgument)
        if inMemory {
            UserDefaults.standard.removeObject(forKey: SafetyCatalog.key)
        }
        #else
        let inMemory = false
        #endif
        return try make(inMemory: inMemory, protector: protector)
    }

    static func seal(directory: URL, protector: any FileProtecting) {
        let manager = FileManager.default
        guard let enumerator = manager.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey]
        ) else {
            return
        }
        for case let file as URL in enumerator {
            let values = try? file.resourceValues(forKeys: [.isRegularFileKey])
            guard values?.isRegularFile == true else { continue }
            do {
                try protector.setProtection(.complete, at: file.path)
            } catch {
                log.error(
                    "File protection failed for \(file.lastPathComponent, privacy: .public): \(String(describing: error), privacy: .private)"
                )
            }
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

enum StoreFailureCode {
    static func describe(_ error: Error) -> String {
        let nsError = error as NSError
        return "\(nsError.domain) \(nsError.code)"
    }
}

enum AppLaunch {
    case ready(ModelContainer)
    case storeFailed(String)

    @MainActor
    static func resolve(openStore: () throws -> ModelContainer) -> AppLaunch {
        do {
            return .ready(try openStore())
        } catch {
            let log = Logger(subsystem: "com.rmh78.osteopraxis", category: "store")
            log.error("Store open failed: \(String(describing: error), privacy: .private)")
            return .storeFailed(StoreFailureCode.describe(error))
        }
    }
}
