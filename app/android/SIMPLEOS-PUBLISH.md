# Simple OS ZIP publishing

The Android app checks the **Simple Accounts** Supabase project for published Simple OS ZIP packages.

## Package structure

Each release ZIP contains:

- `manifest.json` with `format: SIMPLE_OS_PACKAGE`, `version`, and `version_code`
- `system/` for desktop configuration
- `apps/` for the built-in app catalog
- `defaults/` for default OS data
- `resources/` for desktop icons and other replaceable assets
- `themes/` for desktop theme definitions

The installer replaces only the managed `system/`, `apps/`, `defaults/`, `resources/`, and `themes/` folders. It preserves `user/` and keeps a backup of the previous managed folders.

## Automatic publishing

1. Update the files in `app/android/simpleos-package/` and increase the package version and version code.
2. Merge the change to `main`.
3. The **Build Simple OS ZIP** workflow validates the package, creates the ZIP and SHA-256 file, and publishes a tagged GitHub release.
4. When the Android app checks for OS updates, it calls the Supabase `sync-simpleos-release` Edge Function. That function accepts only the official Simple repository release, verifies the ZIP checksum, uploads it to the private `simple-os-releases` bucket, and publishes its metadata in `public.simple_os_releases`.
5. The app downloads the ZIP from Supabase Storage and installs it while preserving user files.

The Android app contains only the Supabase publishable key. The service-role key is used only inside the Edge Function and must never be placed in the app, repository, or ZIP.

## Desktop architecture

The Android APK is the SimpleOS shell engine: it renders the desktop, Start menu, taskbar, native app windows, window movement/resizing/minimize/maximize/close behavior, and app launch handlers. The OS ZIP supplies updateable data and resources: desktop layout/configuration, app catalog, icon mappings, theme definitions, and defaults. ZIP updates cannot add new native Android window code; new native window types or new engine behavior require an APK update. The app catalog's `entry` values must map to handlers supported by the installed engine.
