import SwiftData
import SwiftUI

@main
struct OsteoPraxisApp: App {
    private let container: ModelContainer

    init() {
        do {
            container = try AppModelContainer.makeForAppLaunch()
        } catch {
            fatalError("The local store did not open: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ShellView()
        }
        .modelContainer(container)
    }
}
