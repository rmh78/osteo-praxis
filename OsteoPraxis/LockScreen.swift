import SwiftUI
import UIKit

struct LockScreen: View {
    @Bindable var lock: AppLock
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: symbolName)
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text("lock.title")
                .font(.title)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("lock.title")
            Text(LocalizedStringKey(lock.gate.messageKey))
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier(lock.gate.offersSettings ? "lock.passcodeMissing" : "lock.body")
            if lock.gate.offersUnlock {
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
            if lock.gate.offersSettings {
                Button("lock.settings") {
                    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                    openURL(url)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("lock.settings")
            }
        }
        .padding(32)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var symbolName: String {
        switch lock.gate {
        case .authenticate(.touchID):
            "touchid"
        case .authenticate(.faceID):
            "faceid"
        case .authenticate(.opticID), .authenticate(.none), .passcodeMissing:
            "lock.fill"
        }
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
