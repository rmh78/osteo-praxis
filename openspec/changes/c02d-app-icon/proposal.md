# Proposal

## Why

Xcode Cloud build 3 on `main` archived and exported, then failed while preparing the build for App Store Connect. The built app had no icon. `ASSETCATALOG_COMPILER_APPICON_NAME` was empty, so the Info.plist had no `CFBundleIconName`.

## What Changes

- Add the designed `AppIcon` image set. One 1024x1024 RGB PNG, no alpha channel, for the universal iOS size.
- Set `ASSETCATALOG_COMPILER_APPICON_NAME` to `AppIcon`.
- Record that the icon is a designed asset in `docs/xcode-cloud.md`.

## Capabilities

### New Capabilities

- `app-icon`: The built app names `AppIcon` and includes that primary icon entry.

### Modified Capabilities

None.

## Impact

- This change does not touch the MDR boundary. The icon is a static designed asset. The app still does not generate a diagnosis, a red-flag alert, or a treatment suggestion.
- There is still no patient record. No patient data is sent over the network.
