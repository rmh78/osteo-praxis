import SwiftUI

struct OsteoTheme: Equatable, Sendable {
    struct Spacing: Equatable, Sendable {
        var xs: CGFloat = 8
        var sm: CGFloat = 16
        var md: CGFloat = 24
        var lg: CGFloat = 32
    }

    struct Radius: Equatable, Sendable {
        var card: CGFloat = 14
        var control: CGFloat = 10
        var pill: CGFloat = 999
    }

    var spacing = Spacing()
    var radius = Radius()
    var wideBreakpoint: CGFloat = 900
    var readableMeasure: CGFloat = 720
    var controlMinHeight: CGFloat = 44

    static let standard = OsteoTheme()
}

extension EnvironmentValues {
    @Entry var osteoTheme = OsteoTheme.standard
    @Entry var osteoLayoutWidth: CGFloat = 0

    var isWideOsteoLayout: Bool {
        osteoLayoutWidth >= osteoTheme.wideBreakpoint
    }
}

extension Color {
    static let osteoCanvas = Color("osteoCanvas")
    static let osteoCard = Color("osteoCard")
    static let osteoSubtle = Color("osteoSubtle")
    static let osteoHairline = Color("osteoHairline")
    static let osteoTextPrimary = Color("osteoTextPrimary")
    static let osteoTextSecondary = Color("osteoTextSecondary")
    static let osteoAccent = Color("osteoAccent")
    static let osteoAccentSoft = Color("osteoAccentSoft")
    static let osteoAccentInk = Color("osteoAccentInk")
    static let osteoDestructive = Color("osteoDestructive")
}

extension ShapeStyle where Self == Color {
    static var osteoCanvas: Color { .osteoCanvas }
    static var osteoCard: Color { .osteoCard }
    static var osteoSubtle: Color { .osteoSubtle }
    static var osteoHairline: Color { .osteoHairline }
    static var osteoTextPrimary: Color { .osteoTextPrimary }
    static var osteoTextSecondary: Color { .osteoTextSecondary }
    static var osteoAccent: Color { .osteoAccent }
    static var osteoAccentSoft: Color { .osteoAccentSoft }
    static var osteoAccentInk: Color { .osteoAccentInk }
    static var osteoDestructive: Color { .osteoDestructive }
}

extension InspectionCategoryStyle {
    var color: Color {
        Color(red: red, green: green, blue: blue)
    }
}
