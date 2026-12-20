import SwiftUI

struct OsteoColumns<Leading: View, Trailing: View>: View {
    @Environment(\.osteoTheme) private var theme
    @Environment(\.osteoLayoutWidth) private var layoutWidth
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    var body: some View {
        if layoutWidth >= theme.wideBreakpoint {
            HStack(alignment: .top, spacing: theme.spacing.sm) {
                leading
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                trailing
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        } else {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                leading
                trailing
            }
        }
    }
}
