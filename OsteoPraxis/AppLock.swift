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

enum BiometryKind: Equatable, Sendable {
    case none
    case touchID
    case faceID
    case opticID
}

enum LockGate: Equatable, Sendable {
    case authenticate(BiometryKind)
    case passcodeMissing

    var messageKey: String {
        switch self {
        case .passcodeMissing:
            "lock.passcodeMissing"
        case .authenticate(.none):
            "lock.body.passcode"
        case .authenticate(.touchID):
            "lock.body.touchID"
        case .authenticate(.faceID):
            "lock.body.faceID"
        case .authenticate(.opticID):
            "lock.body.opticID"
        }
    }

    var offersUnlock: Bool {
        if case .authenticate = self { return true }
        return false
    }

    var offersSettings: Bool {
        self == .passcodeMissing
    }
}

struct LockHardware: Equatable, Sendable {
    var biometry: BiometryKind
    var passcodeSet: Bool
}

enum UnlockResult: Equatable, Sendable {
    case success
    case failed
    case passcodeNotSet
}

func lockGate(biometry: BiometryKind, passcodeSet: Bool) -> LockGate {
    guard passcodeSet else { return .passcodeMissing }
    return .authenticate(biometry)
}

func biometryKind(_ type: LABiometryType) -> BiometryKind {
    switch type {
    case .none:
        return .none
    case .touchID:
        return .touchID
    case .faceID:
        return .faceID
    case .opticID:
        return .opticID
    @unknown default:
        return .none
    }
}

func isPasscodeNotSet(_ error: NSError?) -> Bool {
    guard let error else { return false }
    if let laError = error as? LAError {
        return laError.code == .passcodeNotSet
    }
    return error.domain == LAError.errorDomain && error.code == LAError.passcodeNotSet.rawValue
}

protocol DeviceAuthenticating: Sendable {
    func hardware() -> LockHardware
    func authenticate(reason: String) async -> UnlockResult
}

struct SystemAuthenticator: DeviceAuthenticating {
    func hardware() -> LockHardware {
        let context = LAContext()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
        return LockHardware(
            biometry: biometryKind(context.biometryType),
            passcodeSet: !isPasscodeNotSet(error)
        )
    }

    func authenticate(reason: String) async -> UnlockResult {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return isPasscodeNotSet(error) ? .passcodeNotSet : .failed
        }
        do {
            let accepted = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            return accepted ? .success : .failed
        } catch let laError as LAError where laError.code == .passcodeNotSet {
            return .passcodeNotSet
        } catch {
            return .failed
        }
    }
}

@MainActor
@Observable
final class AppLock {
    private(set) var isLocked: Bool
    private(set) var coverVisible = false
    private(set) var unlockFailed = false
    private(set) var gate: LockGate
    var timeout: LockTimeout {
        didSet { UserDefaults.standard.set(timeout.rawValue, forKey: LockTimeout.storageKey) }
    }

    private var backgroundedAt: ContinuousClock.Instant?
    private let authenticator: any DeviceAuthenticating
    private let now: () -> ContinuousClock.Instant
    private let holdsDebugGate: Bool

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
        let initial = Self.initialGate(authenticator: authenticator)
        self.gate = initial.gate
        self.holdsDebugGate = initial.holdsDebugGate
    }

    func sceneChanged(_ phase: ScenePhase) {
        switch phase {
        case .active:
            coverVisible = false
            refreshGate()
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
        guard gate.offersUnlock else { return }
        let reason = String(localized: "lock.reason")
        switch await authenticator.authenticate(reason: reason) {
        case .success:
            isLocked = false
            unlockFailed = false
        case .failed:
            unlockFailed = true
        case .passcodeNotSet:
            gate = .passcodeMissing
            unlockFailed = false
        }
    }

    func unlockWithoutPrompt() {
        isLocked = false
        unlockFailed = false
    }

    private func refreshGate() {
        guard !holdsDebugGate else { return }
        let hardware = authenticator.hardware()
        gate = lockGate(biometry: hardware.biometry, passcodeSet: hardware.passcodeSet)
    }

    private static func initialGate(authenticator: any DeviceAuthenticating) -> (gate: LockGate, holdsDebugGate: Bool) {
        #if DEBUG
        if let forced = debugLockGate(arguments: ProcessInfo.processInfo.arguments) {
            return (forced, true)
        }
        #endif
        let hardware = authenticator.hardware()
        return (lockGate(biometry: hardware.biometry, passcodeSet: hardware.passcodeSet), false)
    }
}

#if DEBUG
func debugLockGate(arguments: [String]) -> LockGate? {
    if arguments.contains("-uiTestPasscodeMissing") {
        return .passcodeMissing
    }
    guard let flag = arguments.firstIndex(of: "-uiTestBiometry") else { return nil }
    let next = arguments.index(after: flag)
    guard arguments.indices.contains(next) else { return nil }
    switch arguments[next] {
    case "touchID":
        return .authenticate(.touchID)
    case "faceID":
        return .authenticate(.faceID)
    case "opticID":
        return .authenticate(.opticID)
    case "none":
        return .authenticate(.none)
    default:
        return nil
    }
}
#endif
