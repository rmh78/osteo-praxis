# app-icon Specification

## Purpose

The iPad app icon is the designed 1024 pixel image, and the built bundle names it AppIcon.

## Requirements

### Requirement: Designed app icon
The app SHALL include an asset catalog image set named `AppIcon`. That set SHALL contain one universal iOS image at 1024x1024. The image SHALL be an 8-bit RGB PNG with no alpha channel. `ASSETCATALOG_COMPILER_APPICON_NAME` SHALL be `AppIcon`. The image SHALL be the designed asset, not a generated placeholder.

#### Scenario: Source image
- **WHEN** the `AppIcon` image set is inspected
- **THEN** it SHALL contain one 1024x1024 RGB PNG with no alpha channel

### Requirement: Built icon name
The built app Info.plist SHALL set `CFBundleIconName` to `AppIcon`. It SHALL include `CFBundleIcons` and `CFBundleIcons~ipad`. The iPad primary icon name SHALL be `AppIcon`.

#### Scenario: Release Info.plist
- **WHEN** a Release build of the app finishes
- **THEN** the top-level `CFBundleIconName` SHALL be `AppIcon`, `CFBundleIcons` SHALL be present, and `CFBundleIcons~ipad` SHALL name `AppIcon` as the primary icon
