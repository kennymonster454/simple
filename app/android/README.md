# Simple Android 2.2.0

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


## AI Cloud streaming bridge

Install AI Cloud Android 1.0.2 alongside Simple. In AI Cloud, select Localhost, Groq, or Custom API, enter the endpoint/model and optional key, then tap **ACTIVATE CONNECTION**. AI Cloud starts a foreground local bridge at `http://127.0.0.1:8765`. Simple 2.1.8's Gemini tab checks `/status` and consumes streaming chat completions from `/v1/chat/completions`. The bridge binds only to loopback and forwards provider SSE tokens to Simple.


## Simple OS desktop

Launch the in-app desktop from the Simple command screen with `simple os` or `simpleoOS`. It is an Android Activity inside the existing Simple APK, not a separate operating-system installation. The desktop includes movable/resizable app windows, Files, Notes, Browser, Terminal, Settings, a GitHub-release APK updater, and a `.simple` app opener. Files created by the desktop are stored in the app-scoped `SimpleOS` folder. Android's document picker can import app packages and files.

### `.simple` app package format

A `.simple` app is a UTF-8 JSON file. Use `format: "SIMPLE_APP"`, a `name`, `type` (`html` or `text`), and an `entry` containing the HTML or text to display. Example:

```json
{
  "format": "SIMPLE_APP",
  "appId": "hello-world",
  "version": "1.0.0",
  "name": "Hello World",
  "type": "html",
  "entry": "<!doctype html><html><body><h1>Hello from Simple OS</h1></body></html>"
}
```

The package runs inside a sandboxed WebView window. It does not execute native Android code. The Settings app can check the latest GitHub release and hand a downloaded APK to Android's Package Installer. Android still requires the user to allow installs from Simple and confirm the update.
