import Foundation
import SwiftData

@MainActor
enum AppModelContainer {
    static let uiTestFixturesArgument = "-uiTestFixtures"

    static func make(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([PersistenceProbe.self])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    static func makeForAppLaunch() throws -> ModelContainer {
        let inMemory = ProcessInfo.processInfo.arguments.contains(uiTestFixturesArgument)
        return try make(inMemory: inMemory)
    }
}
