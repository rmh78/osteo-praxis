import SwiftUI
import Testing
@testable import OsteoPraxis

struct OsteoThemeTests {
    @Test func wideLayoutStartsAtNineHundredPoints() {
        var values = EnvironmentValues()
        values.osteoLayoutWidth = 899
        #expect(!values.isWideOsteoLayout)
        values.osteoLayoutWidth = 900
        #expect(values.isWideOsteoLayout)
    }

    @Test func standardThemeUsesTheEightPointGrid() {
        let theme = OsteoTheme.standard
        #expect(theme.spacing.xs == 8)
        #expect(theme.spacing.sm == 16)
        #expect(theme.radius.card == 14)
        #expect(theme.radius.control == 10)
        #expect(theme.controlMinHeight == 44)
        #expect(theme.readableMeasure == 720)
    }
}
