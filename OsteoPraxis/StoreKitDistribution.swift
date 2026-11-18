import StoreKit

enum StoreKitDistribution {
    static func read() async -> DistributionRead {
        do {
            let result = try await AppTransaction.shared
            guard case .verified(let transaction) = result else {
                return .failed
            }
            return environment(transaction.environment)
        } catch {
            return .failed
        }
    }

    private static func environment(_ environment: AppStore.Environment) -> DistributionRead {
        if environment == .sandbox {
            return .environment(.sandbox)
        }
        if environment == .xcode {
            return .environment(.xcode)
        }
        if environment == .production {
            return .environment(.production)
        }
        return .failed
    }
}
