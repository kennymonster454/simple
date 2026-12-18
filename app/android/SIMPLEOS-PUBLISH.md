# Simple OS ZIP publishing

The Android app checks the **Simple Accounts** Supabase project for published Simple OS ZIP packages.

## Package structure

Each release ZIP contains the actual desktop implementation:

- `desktop/index.html` — desktop document and app host
- `desktop/css/` — desktop, taskbar, window, and app styling
- `desktop/js/` — window manager, launchers, and built-in app interfaces
- `system/` — desktop configuration
- `apps/` — app catalog
- `defaults/` — default OS data
- `resources/` — icons and replaceable resources
- `themes/` — theme definitions

The desktop shell, taskbar, Start menu, window controls, Files, Notes, Smail, Browser, Terminal, and Settings interfaces are loaded from the installed ZIP. They are not assembled by native Android Views.

## Android host responsibilities

The APK hosts the local desktop in a WebView and exposes a deliberately small `SimpleNative` bridge for Android-only capabilities, including app update checks, OS ZIP update checks, file selection, app-private user storage, and Simple Accounts/Smail operations. Session tokens remain in the Android Keystore-backed session store; they are never passed into desktop JavaScript.

The local desktop is loaded from the app's private SimpleOS package directory. JavaScript file access to arbitrary local paths and universal file URL access are disabled. The bridge constrains user file paths to the SimpleOS `user/` directory.

The APK also bundles the initial package assets so a first launch can display the desktop without requiring a prior ZIP download. Later desktop changes are delivered through OS ZIP updates. Changes to the Android bridge or other native Android capabilities require an APK update.

## Updates and preservation

The OS ZIP updater replaces only the managed `desktop/`, `system/`, `apps/`, `defaults/`, `resources/`, and `themes/` folders. It backs up the previous managed folders and preserves `user/` files. The APK updater is a separate flow and installs a signed Android APK.

## Automatic publishing

1. Update files in `app/android/simpleos-package/` and increase the package version and version code.
2. Merge the change to `main`.
3. The **Build Simple OS ZIP** workflow validates the manifest and every listed file, creates the ZIP and SHA-256 file, and publishes a tagged GitHub release.
4. When the Android app checks for OS updates, it calls the Supabase `sync-simpleos-release` Edge Function. That function accepts only the official Simple repository release, verifies the ZIP checksum, uploads it to the private `simple-os-releases` bucket, and publishes metadata in `public.simple_os_releases`.
5. The app downloads the ZIP from Supabase Storage, verifies it, and installs it while preserving user files.

The Android app contains only the Supabase publishable key. The service-role key is used only inside the Edge Function and must never be placed in the app, repository, or ZIP.
