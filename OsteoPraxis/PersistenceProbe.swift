import Foundation
import SwiftData

@Model
final class PersistenceProbe {
    var createdAt: Date

    init(createdAt: Date) {
        self.createdAt = createdAt
    }
}
