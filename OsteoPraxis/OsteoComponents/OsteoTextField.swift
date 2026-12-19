import SwiftUI

struct OsteoTextField: View {
    var title: LocalizedStringKey
    @Binding var text: String
    var axis: Axis = .horizontal
    @Environment(\.osteoTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = 44
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.osteoTextPrimary)
            TextField("", text: $text, axis: axis == .vertical ? .vertical : .horizontal)
                .focused($focused)
                .font(.body)
                .foregroundStyle(Color.osteoTextPrimary)
                .padding(.horizontal, theme.spacing.xs)
                .frame(minHeight: minHeight, alignment: .leading)
                .background(Color.osteoSubtle, in: RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: theme.radius.control, style: .continuous)
                        .stroke(focused ? Color.osteoAccent : Color.osteoHairline, lineWidth: focused ? 2 : 1)
                }
        }
        .accessibilityElement(children: .contain)
    }
}
