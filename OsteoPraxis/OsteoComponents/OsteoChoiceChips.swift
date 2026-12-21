import SwiftUI

struct OsteoChoiceChips<Option: Hashable>: View {
    var options: [Option]
    @Binding var selection: Option?
    var title: (Option) -> LocalizedStringKey
    var identifier: ((Option) -> String)? = nil
    @Environment(\.osteoTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = 44

    var body: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                let selected = selection == option
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(selected ? Color.osteoAccentInk : Color.osteoTextPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, theme.spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: minHeight)
                        .background(
                            selected ? Color.osteoAccent : Color.osteoSubtle,
                            in: Capsule()
                        )
                        .overlay {
                            Capsule()
                                .stroke(selected ? Color.osteoAccent : Color.osteoHairline, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier(identifier?(option) ?? "")
            }
        }
    }
}
