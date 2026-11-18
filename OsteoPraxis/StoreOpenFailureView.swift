import SwiftUI

struct StoreOpenFailureView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "externaldrive.badge.exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("store.error.title")
                .font(.title2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("store.error.title")
            Text("store.error.body")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
