import SwiftUI

struct ShellView: View {
    var body: some View {
        NavigationStack {
            List {
                Text("patients.empty")
                    .accessibilityIdentifier("patients.empty")
            }
            .navigationTitle(Text("shell.title"))
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
