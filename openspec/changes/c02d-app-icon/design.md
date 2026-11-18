# Design

## Context

The scaffold set `ASSETCATALOG_COMPILER_APPICON_NAME` to an empty string because the catalog had no `AppIcon` set and `actool` failed the build. App Store Connect rejects an upload that has no 1024 app icon. The icon file is a designed asset.

## Goals / Non-Goals

**Goals:**

- The Release app Info.plist sets `CFBundleIconName` to `AppIcon` and includes `CFBundleIcons`.
- The source PNG is 1024x1024 RGB with no alpha channel.
- The catalog uses one universal iOS 1024 image.

**Non-Goals:**

- Alternate icons, dark or tinted variants, or a generator script.
- `UIRequiresFullScreen`. The built Info.plist already lists all four iPad orientations, and `UILaunchScreen` is present.
- Creating certificates, profiles, or an App Store Connect record.

## Decisions

- The image set is `AppIcon.appiconset` with one `universal` / `ios` / `1024x1024` entry. That is the single-size iOS icon.
- The PNG bytes are the designed file. Nothing in the repo redraws them.
- `actool` writes `CFBundleIconName` under `CFBundleIcons~ipad` and leaves the top-level key unset. `INFOPLIST_KEY_CFBundleIconName` does not change the built plist. A build phase sets the top-level key to `AppIcon` after the plist exists.
- A Release archive from the single 1024 image includes `AppIcon76x76@2x~ipad.png` at 152x152 with no alpha channel. The appiconset stays one image.
- A hosted unit test reads `CFBundleIconName` and `CFBundleIcons~ipad` from the app Info.plist. That is the upload contract.

## Risks / Trade-offs

- Local checks cannot submit to App Store Connect. The stand-in is the Release Info.plist plus the PNG properties `sips` reports.
- The iPad Air 11-inch (M3) simulator is not installed. Screenshots and tests use iPad Air 11-inch (M4) on iOS 27.0.
