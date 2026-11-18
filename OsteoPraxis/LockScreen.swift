import SwiftUI

struct LockScreen: View {
    @Bindable var lock: AppLock

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text("lock.title")
                .font(.title)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("lock.title")
            Text("lock.body")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if lock.unlockFailed {
                Text("lock.failed")
                    .accessibilityIdentifier("lock.failed")
            }
            Button("lock.unlock") {
                Task { await lock.unlock() }
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("lock.unlock")
        }
        .padding(32)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct PrivacyCover: View {
    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground)
            VStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                Text(verbatim: "Osteo Praxis")
                    .font(.largeTitle)
            }
        }
        .ignoresSafeArea()
        .accessibilityIdentifier("lock.cover")
    }
}
