import Foundation
import Observation

enum StoreEnvironment: Equatable, Sendable {
    case production
    case sandbox
    case xcode
}

enum DistributionRead: Equatable, Sendable {
    case environment(StoreEnvironment)
    case failed
}

enum DistributionChannel: Equatable, Sendable {
    case `internal`
    case hidden

    static func from(_ read: DistributionRead) -> DistributionChannel {
        switch read {
        case .environment(.sandbox), .environment(.xcode):
            .`internal`
        case .environment(.production), .failed:
            .hidden
        }
    }
}

@MainActor
@Observable
final class DistributionGate {
    private(set) var channel: DistributionChannel = .hidden
    @ObservationIgnored private var resolved = false
    @ObservationIgnored private let read: @Sendable () async -> DistributionRead

    init(read: @escaping @Sendable () async -> DistributionRead = StoreKitDistribution.read) {
        self.read = read
        #if DEBUG
        applyLaunchChannel(ProcessInfo.processInfo.arguments)
        #endif
    }

    #if DEBUG
    init(
        arguments: [String],
        read: @escaping @Sendable () async -> DistributionRead
    ) {
        self.read = read
        applyLaunchChannel(arguments)
    }
    #endif

    func resolveOnce() async {
        guard !resolved else { return }
        resolved = true
        channel = DistributionChannel.from(await read())
    }

    #if DEBUG
    private func applyLaunchChannel(_ arguments: [String]) {
        guard let override = Self.launchChannel(from: arguments) else { return }
        channel = override
        resolved = true
    }

    private static func launchChannel(from arguments: [String]) -> DistributionChannel? {
        guard let index = arguments.firstIndex(of: "-uiTestDistribution") else {
            return nil
        }
        let next = arguments.index(after: index)
        guard next < arguments.endIndex else { return nil }
        switch arguments[next] {
        case "internal":
            return .`internal`
        case "hidden":
            return .hidden
        default:
            return nil
        }
    }
    #endif
}
