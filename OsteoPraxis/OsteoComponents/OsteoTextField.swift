import SwiftUI

struct OsteoTextField: View {
    var title: LocalizedStringKey
    @Binding var text: String
    var axis: Axis = .horizontal
    var identifier: String = ""
    var labelIdentifier: String = ""
    var externalFocus: FocusState<Bool>.Binding? = nil
    @Environment(\.osteoTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = 44
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.osteoTextPrimary)
                .accessibilityIdentifier(labelIdentifier)
            field
                .font(.body)
                .foregroundStyle(Color.osteoTextPrimary)
                .padding(.horizontal, theme.spacing.xs)
                .frame(maxWidth: .infinity, minHeight: minHeight, alignment: axis == .vertical ? .topLeading : .leading)
                .background(Color.osteoSubtle, in: RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                        .stroke(isFocused ? Color.osteoAccent : Color.osteoHairline, lineWidth: isFocused ? 2 : 1)
                }
                .contentShape(Rectangle())
                .accessibilityLabel(Text(title))
                .accessibilityIdentifier(identifier)
        }
    }

    @ViewBuilder
    private var field: some View {
        let input = TextField("", text: $text, axis: axis == .vertical ? .vertical : .horizontal)
        if let externalFocus {
            input.focused(externalFocus)
        } else {
            input.focused($focused)
        }
    }

    private var isFocused: Bool {
        externalFocus?.wrappedValue ?? focused
    }
}
