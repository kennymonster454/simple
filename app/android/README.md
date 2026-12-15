# Simple Android

The Android app is built by GitHub Actions from `app/android`.

It provides an Android-native command interface for basic Simple commands. The
existing `Microsoft.PowerShell_profile.ps1` remains the Windows PowerShell
engine. Windows PowerShell 5.1 cannot run directly on Android, so Windows-only
profile commands are not automatically available in this APK.

Build output: `app/android/app/build/outputs/apk/release/app-release-unsigned.apk`.
