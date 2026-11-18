import Foundation
import LocalAuthentication
import Observation
import SwiftUI

enum LockTimeout: Int, CaseIterable, Identifiable, Hashable, Sendable {
    case immediate = 0
    case oneMinute = 60
    case fiveMinutes = 300

    var id: Int { rawValue }

    var titleKey: String {
        switch self {
        case .immediate: "lock.timeout.immediate"
        case .oneMinute: "lock.timeout.minute"
        case .fiveMinutes: "lock.timeout.fiveMinutes"
        }
    }

    static let storageKey = "lockTimeout"

    static func stored() -> LockTimeout {
        guard UserDefaults.standard.object(forKey: storageKey) != nil else { return .oneMinute }
        return LockTimeout(rawValue: UserDefaults.standard.integer(forKey: storageKey)) ?? .oneMinute
    }
}

protocol DeviceAuthenticating: Sendable {
    func authenticate(reason: String) async -> Bool
}

struct SystemAuthenticator: DeviceAuthenticating {
    func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return false
        }
        do {
            return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
        } catch {
            return false
        }
    }
}

@MainActor
@Observable
final class AppLock {
    private(set) var isLocked: Bool
    private(set) var coverVisible = false
    private(set) var unlockFailed = false
    var timeout: LockTimeout {
        didSet { UserDefaults.standard.set(timeout.rawValue, forKey: LockTimeout.storageKey) }
    }

    private var backgroundedAt: ContinuousClock.Instant?
    private let authenticator: any DeviceAuthenticating
    private let now: () -> ContinuousClock.Instant

    init(
        authenticator: any DeviceAuthenticating,
        timeout: LockTimeout? = nil,
        now: @escaping () -> ContinuousClock.Instant = { ContinuousClock.now },
        startsLocked: Bool = true
    ) {
        self.authenticator = authenticator
        self.timeout = timeout ?? LockTimeout.stored()
        self.now = now
        self.isLocked = startsLocked
    }

    func sceneChanged(_ phase: ScenePhase) {
        switch phase {
        case .active:
            coverVisible = false
            if let started = backgroundedAt {
                let elapsed = started.duration(to: now())
                if elapsed > .seconds(timeout.rawValue) {
                    isLocked = true
                }
                backgroundedAt = nil
            }
        case .inactive:
            coverVisible = true
        case .background:
            coverVisible = true
            if backgroundedAt == nil {
                backgroundedAt = now()
            }
        @unknown default:
            coverVisible = true
        }
    }

    func unlock() async {
        let reason = String(localized: "lock.reason")
        let accepted = await authenticator.authenticate(reason: reason)
        if accepted {
            isLocked = false
            unlockFailed = false
        } else {
            unlockFailed = true
        }
    }

    func unlockWithoutPrompt() {
        isLocked = false
        unlockFailed = false
    }
}
