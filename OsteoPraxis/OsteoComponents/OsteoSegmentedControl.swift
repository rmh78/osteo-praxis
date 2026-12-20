import SwiftUI

struct OsteoSegmentedControl<Option: Hashable>: View {
    var options: [Option]
    @Binding var selection: Option
    var title: (Option) -> LocalizedStringKey
    var identifier: ((Option) -> String)? = nil
    @Environment(\.osteoTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = 44

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                if index > 0 {
                    Rectangle()
                        .fill(Color.osteoHairline)
                        .frame(width: 1)
                        .padding(.vertical, theme.spacing.xs)
                }
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(selection == option ? Color.osteoAccentInk : Color.osteoTextPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: minHeight)
                        .background(selection == option ? Color.osteoAccent : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
                .accessibilityIdentifier(identifier?(option) ?? "")
            }
        }
        .background(Color.osteoSubtle, in: RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                .stroke(Color.osteoHairline, lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous))
    }
}
