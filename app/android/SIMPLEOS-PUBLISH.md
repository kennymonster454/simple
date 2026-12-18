# Publishing a Simple OS ZIP update

The Android app reads published releases from the Supabase project **Simple Accounts**.

## ZIP structure

A package must contain:

- `manifest.json` with `format: SIMPLE_OS_PACKAGE`, `version`, and `version_code`
- `system/` for desktop configuration
- `apps/` for the built-in app catalog
- `defaults/` for default OS data

The installer replaces only those managed directories. It never extracts into or replaces `user/`.

## Publish

1. Run the **Build Simple OS ZIP** GitHub Actions workflow.
2. Download its ZIP artifact.
3. Upload the ZIP to the private Supabase Storage bucket `simple-os-releases`.
4. Insert a row into `public.simple_os_releases` with the exact uploaded `package_path`, SHA-256, version, version code, package size, minimum app version code, and release notes. Set `published = true` only after verifying the uploaded file.
5. The app checks this table and downloads the package using the signed-in user's Supabase session.

The app contains only the Supabase publishable key. Never put a service-role key in the Android app or ZIP.
