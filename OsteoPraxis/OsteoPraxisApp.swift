import SwiftData
import SwiftUI

@main
struct OsteoPraxisApp: App {
    private enum Launch {
        case ready(ModelContainer, DictationSession)
        case storeFailed
    }

    private let launch: Launch

    init() {
        if ProcessInfo.processInfo.arguments.contains("-uiTestStoreFailure") {
            launch = .storeFailed
            return
        }
        do {
            let container = try AppModelContainer.makeForAppLaunch()
            launch = .ready(container, DictationComposition.makeSession())
        } catch {
            launch = .storeFailed
        }
    }

    var body: some Scene {
        WindowGroup {
            switch launch {
            case .ready(let container, let session):
                DictationTestView(session: session)
                    .modelContainer(container)
            case .storeFailed:
                StoreOpenFailureView()
            }
        }
    }
}
