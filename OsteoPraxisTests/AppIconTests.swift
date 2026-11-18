import Foundation
import Testing

struct AppIconTests {
    @Test func builtAppNamesTheAppIcon() throws {
        let info = try #require(Bundle.main.infoDictionary)
        #expect(info["CFBundleIconName"] as? String == "AppIcon")

        let icons = try #require(info["CFBundleIcons"] as? [String: Any])
        #expect(icons["CFBundlePrimaryIcon"] != nil)

        let ipadIcons = try #require(info["CFBundleIcons~ipad"] as? [String: Any])
        let primary = try #require(ipadIcons["CFBundlePrimaryIcon"] as? [String: Any])
        #expect(primary["CFBundleIconName"] as? String == "AppIcon")
    }
}
