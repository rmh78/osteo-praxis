import SwiftUI

struct OsteoChoiceChips<Option: Hashable>: View {
    var options: [Option]
    @Binding var selection: Option
    var title: (Option) -> LocalizedStringKey
    var identifier: ((Option) -> String)? = nil
    @Environment(\.osteoTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = 44

    var body: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(selection == option ? Color.osteoAccentInk : Color.osteoTextPrimary)
                        .padding(.horizontal, theme.spacing.sm)
                        .frame(minHeight: minHeight)
                        .background(
                            selection == option ? Color.osteoAccent : Color.osteoSubtle,
                            in: Capsule()
                        )
                        .overlay {
                            Capsule()
                                .stroke(selection == option ? Color.osteoAccent : Color.osteoHairline, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
                .accessibilityIdentifier(identifier?(option) ?? "")
            }
        }
    }
}
