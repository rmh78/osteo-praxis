# Create the Xcode Cloud workflows

You create two workflows for Osteo Praxis. The repository already prepares the project. You do not create a certificate or a profile, and you do not pass `-allowProvisioningUpdates`.

The App Store Connect app already exists. Do not change that record.

| Fact | Value |
|---|---|
| Team ID | 7H4A6PWSPS |
| Bundle ID | com.rmh78.osteopraxis |
| App | Osteo Praxis |
| Apple ID | 6836310340 |
| Xcode | 27.2 |

Use team 7H4A6PWSPS. Do not use team K7NUUHY6NB.

## What the repository already does

`ci_scripts/ci_post_clone.sh` runs after Xcode Cloud clones the repository.

1. It downloads XcodeGen 2.47.0 and checks the zip SHA-256.
2. It writes `Local.xcconfig` from `CI_TEAM_ID`. When that variable is unset, the team is 7H4A6PWSPS.
3. It sets `CURRENT_PROJECT_VERSION` from `CI_BUILD_NUMBER`. When that variable is unset, the build number is 1.
4. It runs `xcodegen generate`.

`Signing.xcconfig` includes `Local.xcconfig` and sets automatic signing. The app target and both test targets use that file. `ITSAppUsesNonExemptEncryption` is NO. `PrivacyInfo.xcprivacy` is a resource of the app target. `TestFlight/WhatToTest.de-DE.txt` and `TestFlight/WhatToTest.en-US.txt` are the tester notes. They describe the fictional dictation test only.

`Local.xcconfig` is gitignored. The script overwrites it in the clone. Keep your own copy on a Mac you use for device installs.

## Create the archive workflow

In App Store Connect, open Osteo Praxis, then Xcode Cloud, then create a workflow.

1. Name the workflow `Archive main`.
2. Choose the scheme `OsteoPraxis`.
3. Set the start condition to branch changes on `main`.
4. Set the environment to Xcode 27.2.
5. Leave `CI_TEAM_ID` unset, or set it to `7H4A6PWSPS`.
6. Add an Archive action.
7. Add a post-action that deploys the archive to TestFlight Internal Testing.
8. Save the workflow.

A push to `main` then archives and sends the build to internal testers. The script supplies the team and the build number before the archive starts.

## Create the pull request test workflow

Create a second workflow in the same place.

1. Name the workflow `Test pull requests`.
2. Choose the scheme `OsteoPraxis`.
3. Set the start condition to pull request changes that target `main`.
4. Set the environment to Xcode 27.2.
5. Add a Test action.
6. Choose an iPad simulator on iOS 27.2. Use iPad Air 11-inch (M4) when that simulator is listed. The practice iPad is an iPad Air 11-inch (M3). The M4 simulator is the stand-in.
7. Save the workflow.

Xcode Cloud runs `ci_post_clone.sh` for this workflow as well. The Test action uses the generated project.

## Check a build

After the first archive, confirm three things on the build.

1. The build number matches `CI_BUILD_NUMBER`.
2. Export compliance is already answered, because `ITSAppUsesNonExemptEncryption` is NO.
3. The tester notes are the German and English files in `TestFlight/`.

GitHub Actions does not run this archive. The macOS job in `.github/workflows/ios.yml` starts only from `workflow_dispatch`. Pull requests run the Linux checks.
