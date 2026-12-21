import SwiftUI

struct OsteoCard<Content: View>: View {
    var fillsHeight = false
    @Environment(\.osteoTheme) private var theme
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(theme.spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil, alignment: .topLeading)
            .background(Color.osteoCard, in: RoundedRectangle(cornerRadius: theme.radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: theme.radius.card, style: .continuous)
                    .stroke(Color.osteoHairline, lineWidth: 1)
            }
    }
}
