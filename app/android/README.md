# Simple Android 2.1.3

The Android app is built by GitHub Actions from `app/android`.

The Android runtime loads the native `SIMPLE_PROFILE` file at
`app/src/main/assets/simple-profile.sprof`. The original Windows
`Microsoft.PowerShell_profile.ps1` remains the source of historical Simple
versions. Running `simple update timeline` now reads that PowerShell profile's
GitHub commit history. Choosing a historical entry downloads that exact
PowerShell profile and converts its version metadata and supported English
command patterns into a native Simple Profile. Android never executes
PowerShell code.

A restore creates a backup of the currently installed profile. Run
`simple update` to return to the latest Android Simple Profile.

Build output: `app/build/outputs/apk/release/app-release.apk`.
