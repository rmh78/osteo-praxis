import SwiftUI

struct StoreOpenFailureView: View {
    var code: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "externaldrive.badge.exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text("store.error.title")
                .font(.title2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("store.error.title")
            Text("store.error.body")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            VStack(spacing: 4) {
                Text("store.error.code")
                Text(verbatim: code)
                    .font(.body.monospaced())
                    .textSelection(.enabled)
                    .accessibilityIdentifier("store.error.code")
            }
        }
        .padding(32)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
