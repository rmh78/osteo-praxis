import SwiftData
import SwiftUI

@main
struct OsteoPraxisApp: App {
    private enum Launch {
        case ready(ModelContainer, DictationSession, AppLock)
        case storeFailed(String)
    }

    private let launch: Launch

    init() {
        #if DEBUG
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
        let opened = AppLaunch.resolve {
            try AppModelContainer.makeForAppLaunch(protector: protector)
        }
        switch opened {
        case .ready(let container):
            launch = .ready(container, DictationComposition.makeSession(), lock)
        case .storeFailed(let code):
            launch = .storeFailed(code)
        }
    }

    var body: some Scene {
        WindowGroup {
            switch launch {
            case .ready(let container, let session, let lock):
                RootView(session: session, lock: lock)
                    .modelContainer(container)
            case .storeFailed(let code):
                StoreOpenFailureView(code: code)
            }
        }
    }
}

private struct RootView: View {
    @Bindable var session: DictationSession
    @Bindable var lock: AppLock
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if lock.isLocked {
                LockScreen(lock: lock)
            } else {
                DictationTestView(session: session, lock: lock)
            }
            if lock.coverVisible {
                PrivacyCover()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            lock.sceneChanged(phase)
        }
    }
}
