# Xcode Cloud

Osteo Praxis has two Xcode Cloud workflows. The repository prepares the project. You do not create a certificate or a profile, and you do not pass `-allowProvisioningUpdates`.

The App Store Connect app already exists. Do not change that record.

| Fact | Value |
|---|---|
| Team ID | 7H4A6PWSPS |
| Team | Harald Reinmueller |
| Bundle ID | com.rmh78.osteopraxis |
| App | Osteo Praxis |
| Apple ID | 6836310340 |
| Xcode | 27.2 |

Use team 7H4A6PWSPS. Do not use team K7NUUHY6NB.

## What the repository already does

`ci_scripts/ci_post_clone.sh` runs after Xcode Cloud clones the repository.

1. It chooses the team. The team is 7H4A6PWSPS. Set `OSTEO_TEAM_ID` only to override that team. The override must be 10 uppercase letters or digits. The script refuses `K7NUUHY6NB`. The script does not read `CI_TEAM_ID`.
2. It sets the build number from `CI_BUILD_NUMBER`. When that variable is unset, the build number is 1.
3. It prints the team and the build number.
4. It downloads XcodeGen 2.47.0 and checks the zip SHA-256.
5. It writes `DEVELOPMENT_TEAM` and `CURRENT_PROJECT_VERSION` to `Local.xcconfig`.
6. It runs `xcodegen generate`.

`Signing.xcconfig` includes `Local.xcconfig` and sets automatic signing. The app target and both test targets use that file. `ITSAppUsesNonExemptEncryption` is NO. `PrivacyInfo.xcprivacy` is a resource of the app target. `TestFlight/WhatToTest.de-DE.txt` and `TestFlight/WhatToTest.en-US.txt` are the tester notes. They describe the fictional dictation test only.

The app icon is a designed asset, `OsteoPraxis/Assets.xcassets/AppIcon.appiconset/AppIcon.png`. It is a 1024x1024 RGB PNG with no alpha channel. `ASSETCATALOG_COMPILER_APPICON_NAME` is `AppIcon`. The asset compiler writes that name under `CFBundleIcons~ipad` only. A build phase then sets the top-level `CFBundleIconName` to `AppIcon`.

`Local.xcconfig` is gitignored. The script overwrites it in the clone. Keep your own copy on a Mac you use for device installs.

## Release to TestFlight

The workflow `Release to TestFlight` archives the `OsteoPraxis` scheme when `main` changes. The environment is Xcode 27.2. The post-action deploys the archive to the TestFlight internal group `Intern`.

`ci_post_clone.sh` points that archive at the `TestFlight` configuration. That configuration compiles the fictional sample patient. The scheme's archive configuration stays `Release` for every other workflow, and `Release` does not define `SAMPLE_PATIENT`, so an App Store archive does not contain the fixture.

Xcode Cloud sets `CI_TEAM_ID` to a value that is not a 10-character Apple team id. A workflow cannot override a variable whose name starts with `CI_`. Leave `CI_TEAM_ID` as Xcode Cloud sets it. The script ignores it.

## PR Tests

The workflow `PR Tests` tests the `OsteoPraxis` scheme on pull requests that target `main`. The destination is iPad Air 11-inch (M3) on iOS 27.2. The environment is Xcode 27.2.

Xcode Cloud runs `ci_scripts/ci_post_clone.sh` for this workflow as well. The Test action uses the generated project.

## Check a build

After an archive, confirm three things on the build.

1. The build number matches `CI_BUILD_NUMBER`.
2. Export compliance is already answered, because `ITSAppUsesNonExemptEncryption` is NO.
3. The tester notes are the German and English files in `TestFlight/`.
4. `CFBundleIconName` in the built Info.plist is `AppIcon`.

GitHub Actions does not run this archive. The macOS job in `.github/workflows/ios.yml` starts only from `workflow_dispatch`. Pull requests run the Linux checks.
