import SwiftData
import SwiftUI
import UIKit

@main
struct OsteoPraxisApp: App {
    private enum Launch {
        case ready(ModelContainer, DictationSession, AppointmentDictation, AppLock, DistributionGate)
        case storeFailed(String)
    }

    private let launch: Launch

    init() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-uiTestReduceMotion") {
            UIView.setAnimationsEnabled(false)
        }
        if ProcessInfo.processInfo.arguments.contains("-uiTestStoreFailure") {
            launch = .storeFailed("debug")
            return
        }
        let startsLocked = !ProcessInfo.processInfo.arguments.contains("-uiTestUnlocked")
        #else
        let startsLocked = true
        #endif
        let protector = SystemFileProtection()
        if let recordings = try? RecordingFolder.live(protector: protector) {
            try? recordings.sweep()
        }
        let lock = AppLock(authenticator: SystemAuthenticator(), startsLocked: startsLocked)
        let gate = DistributionGate()
        let opened = AppLaunch.resolve {
            try AppModelContainer.makeForAppLaunch(protector: protector)
        }
        switch opened {
        case .ready(let container):
            launch = .ready(
                container,
                DictationComposition.makeSession(gate: gate),
                DictationComposition.makeAppointmentDictation(gate: gate),
                lock,
                gate
            )
        case .storeFailed(let code):
            launch = .storeFailed(code)
        }
    }

    var body: some Scene {
        WindowGroup {
            switch launch {
            case .ready(let container, let session, let dictation, let lock, let gate):
                RootView(session: session, dictation: dictation, lock: lock, gate: gate)
                    .environment(\.osteoTheme, .standard)
                    .tint(Color.osteoAccent)
                    .modelContainer(container)
            case .storeFailed(let code):
                StoreOpenFailureView(code: code)
            }
        }
    }
}

private struct RootView: View {
    @Bindable var session: DictationSession
    @Bindable var dictation: AppointmentDictation
    @Bindable var lock: AppLock
    var gate: DistributionGate
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if lock.isLocked {
                LockScreen(lock: lock)
            } else if PracticeLaunch.showsDictationTest {
                DictationTestView(session: session, lock: lock, gate: gate)
            } else {
                PracticeRoot(session: session, dictation: dictation, lock: lock, gate: gate)
            }
            if lock.coverVisible {
                PrivacyCover()
            }
        }
        .transaction { transaction in
            if ProcessInfo.processInfo.arguments.contains("-uiTestReduceMotion") {
                transaction.disablesAnimations = true
            }
        }
        .onChange(of: scenePhase) { _, phase in
            lock.sceneChanged(phase)
        }
        .task { await gate.resolveOnce() }
    }
}
