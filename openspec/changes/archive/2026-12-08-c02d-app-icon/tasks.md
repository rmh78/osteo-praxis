# Tasks

## 1. App icon

- [x] 1.1 Add `OsteoPraxis/Assets.xcassets/AppIcon.appiconset` with the designed 1024x1024 RGB PNG and a single universal iOS image entry. Set `ASSETCATALOG_COMPILER_APPICON_NAME` to `AppIcon`. Verify with `sips -g hasAlpha -g pixelWidth -g pixelHeight` and with `plutil` on the Release archive Info.plist. The archive app also contains `AppIcon76x76@2x~ipad.png` at 152x152.
- [x] 1.2 Assert `CFBundleIconName` and `CFBundleIcons~ipad` in `builtAppNamesTheAppIcon`. Verify with the unit test suite.
- [x] 1.3 Capture an iPad simulator Home Screen screenshot that shows the icon under `docs/screenshots/c02d/`.
- [x] 1.4 Note in `docs/xcode-cloud.md` that the icon is a designed asset. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.
