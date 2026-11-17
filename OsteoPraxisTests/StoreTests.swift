import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

@MainActor
struct StoreTests {
    @Test func inMemoryStoreRoundTripsAProbe() throws {
        let container = try AppModelContainer.make(inMemory: true)
        #expect(container.configurations.first?.isStoredInMemoryOnly == true)

        let context = ModelContext(container)
        let createdAt = Date(timeIntervalSince1970: 0)
        context.insert(PersistenceProbe(createdAt: createdAt))
        try context.save()

        let stored = try context.fetch(FetchDescriptor<PersistenceProbe>())
        #expect(stored.count == 1)
        #expect(stored.first?.createdAt == createdAt)
    }
}
