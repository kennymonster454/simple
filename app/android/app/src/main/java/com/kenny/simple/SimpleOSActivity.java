package com.kenny.simple;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.PendingIntent;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageInstaller;
import android.provider.Settings;
import android.graphics.Color;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.Bundle;
import android.os.Build;
import android.view.WindowInsets;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.WebSettings;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebChromeClient;
import android.widget.Button;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.text.DateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Date;
import java.util.Locale;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;
import java.security.MessageDigest;

/** Simple OS: a desktop environment hosted inside the Simple Android application. */
public class SimpleOSActivity extends Activity {
    private static final int PICK_SIMPLE_APP = 701;
    private static final int PICK_ANY_FILE = 702;
    private static final int BG = Color.rgb(13, 29, 48);
    private static final int PANEL = Color.rgb(22, 43, 65);
    private static final int ACCENT = Color.rgb(79, 190, 142);
    private FrameLayout desktop;
    private LinearLayout taskbar;
    private File osHome;
    private int windowCount = 0;
    private final ArrayList<View> openWindows = new ArrayList<>();
    private LinearLayout taskbarWindows;
    private final HashMap<View, Button> windowButtons = new HashMap<>();
    private JSONObject activeTheme = new JSONObject();
    private WebView desktopWebView;
    private FrameLayout embeddedWebViewLayer;
    private WebView embeddedWebView;
    private String embeddedWebViewUrl = "";

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(8, 19, 33));
        getWindow().setNavigationBarColor(Color.rgb(8, 19, 33));
        File ext = getExternalFilesDir(null);
        osHome = new File(ext == null ? getFilesDir() : ext, "SimpleOS");
        if (!osHome.exists()) osHome.mkdirs();
        new File(osHome, "user").mkdirs();
        SharedPreferences setup = getSharedPreferences("simpleos_setup", MODE_PRIVATE);
        // The installed ZIP is the sole source of desktop UI. Never copy desktop assets from the APK.
        if (setup.getBoolean("setup_complete", false) && new File(osHome, "desktop/index.html").isFile()) buildDesktop();
        else showSetupWizard();
    }

    private int dp(float value) { return (int)(value * getResources().getDisplayMetrics().density + 0.5f); }

    private TextView text(String value, int size, int color) {
        TextView v = new TextView(this);
        v.setText(value); v.setTextSize(size); v.setTextColor(color);
        return v;
    }

    private Button button(String label) {
        Button b = new Button(this);
        b.setText(label);
        b.setAllCaps(false);
        return b;
    }

    private void buildDesktop() {
        getWindow().setStatusBarColor(Color.rgb(8, 19, 33));
        getWindow().setNavigationBarColor(Color.rgb(8, 19, 33));
        // Android 15+ enforces edge-to-edge for this target SDK. Keep the
        // desktop WebView inside the system-bar insets so its taskbar cannot
        // be drawn underneath the Android navigation area.
        if (Build.VERSION.SDK_INT >= 30) getWindow().setDecorFitsSystemWindows(false);
        FrameLayout desktopHost = new FrameLayout(this);
        desktopHost.setBackgroundColor(Color.rgb(8, 19, 33));
        desktopWebView = new WebView(this);
        embeddedWebViewLayer = new FrameLayout(this);
        embeddedWebViewLayer.setVisibility(View.GONE);
        WebSettings settings = desktopWebView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(true);
        settings.setAllowContentAccess(false);
        settings.setAllowFileAccessFromFileURLs(false);
        settings.setAllowUniversalAccessFromFileURLs(false);
        settings.setSupportMultipleWindows(false);
        settings.setJavaScriptCanOpenWindowsAutomatically(false);
        desktopWebView.setBackgroundColor(Color.rgb(16, 34, 56));
        desktopWebView.addJavascriptInterface(new SimpleNativeBridge(), "SimpleNative");
        desktopWebView.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri target = request.getUrl();
                String scheme = target.getScheme() == null ? "" : target.getScheme().toLowerCase(Locale.ROOT);
                if ("file".equals(scheme)) {
                    try {
                        String local = new File(target.getPath()).getCanonicalPath();
                        String allowed = new File(osHome, "desktop").getCanonicalPath() + File.separator;
                        if (local.startsWith(allowed)) return false;
                    } catch (Exception ignored) { }
                    return true;
                }
                if ("https".equals(scheme) || "http".equals(scheme)) {
                    try { startActivity(new Intent(Intent.ACTION_VIEW, target)); } catch (Exception ignored) { }
                }
                return true;
            }
        });
        File entry = new File(osHome, "desktop/index.html");
        if (!entry.isFile()) {
            new AlertDialog.Builder(this).setTitle("Simple OS package missing")
                .setMessage("The desktop files are not installed. Use Update OS after signing in to Simple Accounts.")
                .setPositiveButton("OK", null).show();
            return;
        }
        FrameLayout.LayoutParams desktopParams = new FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
        desktopHost.addView(desktopWebView, new FrameLayout.LayoutParams(desktopParams));
        desktopHost.addView(embeddedWebViewLayer, new FrameLayout.LayoutParams(desktopParams));
        setContentView(desktopHost);
        if (Build.VERSION.SDK_INT >= 30) {
            desktopHost.setOnApplyWindowInsetsListener((view, insets) -> {
                android.graphics.Insets systemBars = insets.getInsets(
                    WindowInsets.Type.statusBars()
                    | WindowInsets.Type.navigationBars()
                    | WindowInsets.Type.displayCutout());
                FrameLayout.LayoutParams params = (FrameLayout.LayoutParams) desktopWebView.getLayoutParams();
                if (params.topMargin != systemBars.top || params.bottomMargin != systemBars.bottom) {
                    params.topMargin = systemBars.top;
                    params.bottomMargin = systemBars.bottom;
                    desktopWebView.setLayoutParams(params);
                    embeddedWebViewLayer.setLayoutParams(new FrameLayout.LayoutParams(params));
                }
                return insets;
            });
            desktopHost.requestApplyInsets();
        }
        desktopWebView.loadUrl(Uri.fromFile(entry).toString());
    }

    private String normalizeWebUrl(String value) {
        if (value == null) return null;
        String target = value.trim();
        if (target.isEmpty()) return null;
        if (!target.matches("(?i)^https?://.*")) target = "https://" + target;
        try {
            Uri uri = Uri.parse(target);
            String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.ROOT);
            if (!("http".equals(scheme) || "https".equals(scheme)) || uri.getHost() == null) return null;
            return uri.toString();
        } catch (Exception ignored) { return null; }
    }

    private void showEmbeddedWebView(String value, float x, float y, float width, float height) {
        String target = normalizeWebUrl(value);
        if (target == null || embeddedWebViewLayer == null) return;
        if (embeddedWebView == null) {
            embeddedWebView = new WebView(this);
            WebSettings settings = embeddedWebView.getSettings();
            settings.setJavaScriptEnabled(true);
            settings.setDomStorageEnabled(true);
            settings.setSupportMultipleWindows(false);
            settings.setJavaScriptCanOpenWindowsAutomatically(false);
            embeddedWebView.setWebChromeClient(new WebChromeClient());
            embeddedWebView.setWebViewClient(new WebViewClient() {
                @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                    Uri uri = request.getUrl();
                    String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.ROOT);
                    return !("http".equals(scheme) || "https".equals(scheme));
                }
                @Override public boolean shouldOverrideUrlLoading(WebView view, String url) {
                    String scheme = Uri.parse(url).getScheme();
                    return scheme == null || !(scheme.equalsIgnoreCase("http") || scheme.equalsIgnoreCase("https"));
                }
            });
            embeddedWebViewLayer.addView(embeddedWebView);
        }
        updateEmbeddedWebViewBounds(x, y, width, height);
        embeddedWebViewLayer.setVisibility(View.VISIBLE);
        if (!target.equals(embeddedWebViewUrl)) {
            embeddedWebViewUrl = target;
            embeddedWebView.loadUrl(target);
        }
    }

    private void updateEmbeddedWebViewBounds(float x, float y, float width, float height) {
        if (embeddedWebView == null) return;
        int left = dp(Math.max(0, x));
        int top = dp(Math.max(0, y));
        int w = dp(Math.max(80, width));
        int h = dp(Math.max(80, height));
        FrameLayout.LayoutParams params = new FrameLayout.LayoutParams(w, h);
        params.leftMargin = left;
        params.topMargin = top;
        embeddedWebView.setLayoutParams(params);
    }

    private void navigateEmbeddedWebView(String value) {
        String target = normalizeWebUrl(value);
        if (target == null || embeddedWebView == null) return;
        embeddedWebViewUrl = target;
        embeddedWebView.loadUrl(target);
    }

    private void hideEmbeddedWebView() {
        if (embeddedWebViewLayer != null) embeddedWebViewLayer.setVisibility(View.GONE);
    }

    private void closeEmbeddedWebView() {
        if (embeddedWebView != null) {
            embeddedWebView.stopLoading();
            embeddedWebViewLayer.removeView(embeddedWebView);
            embeddedWebView.destroy();
            embeddedWebView = null;
            embeddedWebViewUrl = "";
        }
        hideEmbeddedWebView();
    }

    private void ensureDefaultPackage() throws Exception {
        String[] folders = {"desktop", "system", "apps", "defaults", "resources", "themes"};
        for (String folder : folders) {
            File target = new File(osHome, folder);
            if (!target.exists()) copyAssetTree(folder, target);
        }
        File manifest = new File(osHome, "manifest.json");
        if (!manifest.isFile()) {
            try (InputStream in = getAssets().open("manifest.json"); FileOutputStream out = new FileOutputStream(manifest)) {
                byte[] buffer = new byte[8192]; int n; while ((n = in.read(buffer)) > 0) out.write(buffer, 0, n);
            }
        }
        File installed = new File(osHome, "installed-os.json");
        if (!installed.isFile() && manifest.isFile()) writeFile(installed, readFile(manifest));
    }

    private void copyAssetTree(String assetPath, File target) throws Exception {
        String[] children = getAssets().list(assetPath);
        if (children != null && children.length > 0) {
            if (!target.exists() && !target.mkdirs()) throw new Exception("Could not create " + target.getName());
            for (String child : children) copyAssetTree(assetPath + "/" + child, new File(target, child));
        } else {
            File parent = target.getParentFile(); if (parent != null) parent.mkdirs();
            try (InputStream in = getAssets().open(assetPath); FileOutputStream out = new FileOutputStream(target)) {
                byte[] buffer = new byte[8192]; int n; while ((n = in.read(buffer)) > 0) out.write(buffer, 0, n);
            }
        }
    }

    public final class SimpleNativeBridge {
        @JavascriptInterface public String getDesktopConfig() {
            try { return readFile(new File(osHome, "system/desktop.json")); } catch (Exception e) { return "{}"; }
        }
        @JavascriptInterface public String getThemeConfig() {
            try { return readFile(new File(osHome, "themes/default.json")); } catch (Exception e) { return "{}"; }
        }
        @JavascriptInterface public String getOsPath() { return new File(osHome, "user").getAbsolutePath(); }
        private File userFile(String relative) throws Exception {
            File root = new File(osHome, "user").getCanonicalFile();
            String clean = relative == null ? "" : relative.replace("\\", "/");
            if (clean.startsWith("/") || clean.matches("(?i)^[a-z]:.*")) throw new Exception("Invalid file path.");
            File result = new File(root, clean).getCanonicalFile();
            if (!result.equals(root) && !result.getPath().startsWith(root.getPath() + File.separator)) throw new Exception("Invalid file path.");
            return result;
        }
        @JavascriptInterface public String listFiles(String relative) {
            org.json.JSONArray rows = new org.json.JSONArray();
            try {
                File folder = userFile(relative);
                File[] files = folder.listFiles();
                if (files != null) {
                    java.util.Arrays.sort(files, (a,b) -> a.getName().compareToIgnoreCase(b.getName()));
                    for (File file : files) {
                        JSONObject row = new JSONObject();
                        row.put("name", file.getName()); row.put("directory", file.isDirectory()); row.put("size", file.length());
                        rows.put(row);
                    }
                }
            } catch (Exception ignored) { }
            return rows.toString();
        }
        @JavascriptInterface public String readTextFile(String relative) {
            try { return readFile(userFile(relative)); } catch (Exception e) { return ""; }
        }
        @JavascriptInterface public boolean writeTextFile(String relative, String value) {
            try { writeFile(userFile(relative), value == null ? "" : value); return true; } catch (Exception e) { return false; }
        }
        @JavascriptInterface public boolean createFolder(String relative) {
            try { return userFile(relative).mkdirs(); } catch (Exception e) { return false; }
        }
        @JavascriptInterface public void pickFile() { runOnUiThread(() -> pickAnyFile()); }
        @JavascriptInterface public void showWebView(String value, float x, float y, float width, float height) {
            runOnUiThread(() -> showEmbeddedWebView(value, x, y, width, height));
        }
        @JavascriptInterface public void setWebViewBounds(float x, float y, float width, float height) {
            runOnUiThread(() -> updateEmbeddedWebViewBounds(x, y, width, height));
        }
        @JavascriptInterface public void navigateWebView(String value) {
            runOnUiThread(() -> navigateEmbeddedWebView(value));
        }
        @JavascriptInterface public void webViewBack() { runOnUiThread(() -> { if (embeddedWebView != null && embeddedWebView.canGoBack()) embeddedWebView.goBack(); }); }
        @JavascriptInterface public void webViewForward() { runOnUiThread(() -> { if (embeddedWebView != null && embeddedWebView.canGoForward()) embeddedWebView.goForward(); }); }
        @JavascriptInterface public void webViewReload() { runOnUiThread(() -> { if (embeddedWebView != null) embeddedWebView.reload(); }); }
        @JavascriptInterface public void hideWebView() { runOnUiThread(() -> hideEmbeddedWebView()); }
        @JavascriptInterface public void closeWebView() { runOnUiThread(() -> closeEmbeddedWebView()); }
        @JavascriptInterface public boolean openExternalUrl(String value) {
            try {
                Uri target = Uri.parse(value);
                String scheme = target.getScheme() == null ? "" : target.getScheme().toLowerCase(Locale.ROOT);
                if (!"https".equals(scheme) && !"http".equals(scheme)) return false;
                runOnUiThread(() -> {
                    try { startActivity(new Intent(Intent.ACTION_VIEW, target)); }
                    catch (Exception ignored) { Toast.makeText(SimpleOSActivity.this, "No browser is available.", Toast.LENGTH_SHORT).show(); }
                });
                return true;
            } catch (Exception e) { return false; }
        }
        @JavascriptInterface public void checkForOsUpdates() { runOnUiThread(() -> SimpleOSActivity.this.checkForOsUpdates()); }
        @JavascriptInterface public void checkForApkUpdates() { runOnUiThread(() -> SimpleOSActivity.this.checkForUpdates()); }
        @JavascriptInterface public void exitOs() { runOnUiThread(() -> finish()); }
        @JavascriptInterface public boolean isSignedIn() {
            String token = SimpleOSSession.getAccessToken(SimpleOSActivity.this);
            String userId = SimpleOSSession.getUserId(SimpleOSActivity.this);
            return token != null && !token.isEmpty() && userId != null && !userId.isEmpty();
        }
        @JavascriptInterface public void openAccounts() { runOnUiThread(() -> showAccountDialog()); }
        @JavascriptInterface public String getInbox() {
            try {
                String token = SimpleOSSession.getAccessToken(SimpleOSActivity.this);
                String userId = SimpleOSSession.getUserId(SimpleOSActivity.this);
                if (token == null || token.isEmpty() || userId == null || userId.isEmpty()) return "[]";
                return SimpleOSBackend.getInbox(token, userId).toString();
            } catch (Exception e) { return "[]"; }
        }
        @JavascriptInterface public boolean sendSmail(String username, String subject, String body) {
            try {
                String token = SimpleOSSession.getAccessToken(SimpleOSActivity.this);
                String userId = SimpleOSSession.getUserId(SimpleOSActivity.this);
                if (token == null || token.isEmpty() || userId == null || userId.isEmpty()) return false;
                JSONObject recipient = SimpleOSBackend.findProfileByUsername(token, username);
                SimpleOSBackend.sendSmail(token, userId, recipient.getString("id"), subject, body);
                return true;
            } catch (Exception e) { return false; }
        }
    }

    private void pickAnyFile() {
        Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        i.setType("*/*"); i.addCategory(Intent.CATEGORY_OPENABLE);
        startActivityForResult(i, PICK_ANY_FILE);
    }

    private JSONObject readDesktopConfig() {
        try {
            File config = new File(osHome, "system/desktop.json");
            if (config.isFile()) return new JSONObject(readFile(config));
        } catch (Exception ignored) { }
        return new JSONObject();
    }

    private JSONObject readThemeConfig() {
        try {
            File theme = new File(osHome, "themes/default.json");
            if (theme.isFile()) return new JSONObject(readFile(theme));
        } catch (Exception ignored) { }
        return new JSONObject();
    }

    private int themeColor(String key, int fallback) {
        try { return Color.parseColor(activeTheme.optString(key, "")); }
        catch (Exception ignored) { return fallback; }
    }

    private void addDesktopIcon(LinearLayout parent, String name, String detail, Runnable action) {
        LinearLayout item = new LinearLayout(this);
        item.setOrientation(LinearLayout.VERTICAL);
        item.setGravity(Gravity.CENTER);
        item.setPadding(dp(4), dp(8), dp(4), dp(8));
        item.setBackgroundColor(Color.argb(35, 255, 255, 255));
        TextView glyph = text(iconFor(name), 27, Color.WHITE);
        glyph.setGravity(Gravity.CENTER);
        item.addView(glyph);
        TextView title = text(name, 13, Color.WHITE);
        title.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        title.setGravity(Gravity.CENTER);
        item.addView(title);
        TextView caption = text(detail, 9, Color.rgb(220, 230, 238));
        caption.setGravity(Gravity.CENTER);
        item.addView(caption);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-1, -2);
        p.bottomMargin = dp(7);
        parent.addView(item, p);
        item.setOnClickListener(v -> action.run());
    }

    private String iconFor(String name) {
        try {
            File icons = new File(osHome, "resources/icons.json");
            if (icons.isFile()) {
                JSONObject map = new JSONObject(readFile(icons));
                String value = map.optString(name.toLowerCase(Locale.ROOT), "");
                if (!value.isEmpty()) return value;
            }
        } catch (Exception ignored) { }
        if (name.equalsIgnoreCase("Files")) return "▣";
        if (name.equalsIgnoreCase("Notes")) return "▤";
        if (name.equalsIgnoreCase("Smail")) return "✉";
        if (name.equalsIgnoreCase("Browser")) return "◎";
        if (name.equalsIgnoreCase("Terminal")) return ">_";
        if (name.equalsIgnoreCase("Apps") || name.equalsIgnoreCase("Simple Apps")) return "▦";
        return "⚙";
    }

    private org.json.JSONArray readAppCatalog() {
        try {
            File catalog = new File(osHome, "apps/catalog.json");
            if (catalog.isFile()) return new JSONObject(readFile(catalog)).optJSONArray("apps");
        } catch (Exception ignored) { }
        return null;
    }

    private void populateDesktopShortcuts(LinearLayout icons) {
        org.json.JSONArray apps = readAppCatalog();
        if (apps == null || apps.length() == 0) {
            addDesktopIcon(icons, "Files", "Browse storage", () -> openFiles());
            addDesktopIcon(icons, "Notes", "Write a note", () -> openNotes(null));
            addDesktopIcon(icons, "Smail", "Simple messages", () -> openSmail());
            addDesktopIcon(icons, "Browser", "Open a web page", () -> openBrowser("https://www.google.com"));
            addDesktopIcon(icons, "Terminal", "Simple OS commands", () -> openTerminal());
            addDesktopIcon(icons, "Apps", "Open a .simple app", () -> pickSimpleApp());
            addDesktopIcon(icons, "Settings", "OS information", () -> openSettings());
            return;
        }
        for (int i = 0; i < apps.length(); i++) {
            JSONObject app = apps.optJSONObject(i);
            if (app == null || !app.optBoolean("desktop", true)) continue;
            String name = app.optString("name", "App");
            String description = app.optString("description", "Open " + name);
            String entry = app.optString("entry", "");
            addDesktopIcon(icons, name, description, () -> launchBuiltin(entry));
        }
    }

    private void launchBuiltin(String entry) {
        switch (entry) {
            case "native:files": openFiles(); break;
            case "native:notes": openNotes(null); break;
            case "native:smail": openSmail(); break;
            case "native:browser": openBrowser("https://www.google.com"); break;
            case "native:terminal": openTerminal(); break;
            case "native:settings": openSettings(); break;
            case "native:os-update": checkForOsUpdates(); break;
            case "native:simple-apps": pickSimpleApp(); break;
            default:
                Toast.makeText(this, "This app entry is not supported by this SimpleOS engine.", Toast.LENGTH_LONG).show();
                break;
        }
    }

    private void showStartMenu(View anchor) {
        org.json.JSONArray apps = readAppCatalog();
        ArrayList<String> labels = new ArrayList<>();
        ArrayList<String> entries = new ArrayList<>();
        if (apps != null) for (int i = 0; i < apps.length(); i++) {
            JSONObject app = apps.optJSONObject(i);
            if (app == null) continue;
            labels.add(app.optString("name", "App"));
            entries.add(app.optString("entry", ""));
        }
        if (labels.isEmpty()) {
            labels.add("Files"); entries.add("native:files");
            labels.add("Notes"); entries.add("native:notes");
            labels.add("Smail"); entries.add("native:smail");
            labels.add("Browser"); entries.add("native:browser");
            labels.add("Terminal"); entries.add("native:terminal");
            labels.add("Simple Apps"); entries.add("native:simple-apps");
            labels.add("Settings"); entries.add("native:settings");
        }
        labels.add("Update OS");
        entries.add("native:os-update");
        labels.add("Exit Simple OS");
        entries.add("native:exit");
        new AlertDialog.Builder(this).setTitle("Start").setItems(labels.toArray(new String[0]), (d, which) -> {
            String entry = entries.get(which);
            if ("native:exit".equals(entry)) finish();
            else launchBuiltin(entry);
        }).show();
    }

    private void addWindow(String title, View content, int preferredWidth, int preferredHeight) {
        LinearLayout shell = new LinearLayout(this);
        shell.setOrientation(LinearLayout.VERTICAL);
        shell.setBackgroundColor(themeColor("window_surface_color", Color.rgb(239, 244, 248)));
        shell.setElevation(dp(12));

        LinearLayout titleBar = new LinearLayout(this);
        titleBar.setGravity(Gravity.CENTER_VERTICAL);
        titleBar.setPadding(dp(12), 0, dp(5), 0);
        titleBar.setBackgroundColor(themeColor("window_titlebar_color", Color.rgb(16, 35, 55)));
        TextView caption = text(title, 14, Color.WHITE);
        caption.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        titleBar.addView(caption, new LinearLayout.LayoutParams(0, dp(42), 1));
        Button minimize = button("—");
        minimize.setTextColor(Color.WHITE);
        titleBar.addView(minimize, new LinearLayout.LayoutParams(dp(38), dp(38)));
        Button maximize = button("□");
        maximize.setTextColor(Color.WHITE);
        titleBar.addView(maximize, new LinearLayout.LayoutParams(dp(38), dp(38)));
        Button close = button("×");
        close.setTextColor(Color.WHITE);
        titleBar.addView(close, new LinearLayout.LayoutParams(dp(42), dp(38)));
        shell.addView(titleBar, new LinearLayout.LayoutParams(-1, dp(42)));

        FrameLayout body = new FrameLayout(this);
        body.setBackgroundColor(themeColor("window_surface_color", Color.rgb(239, 244, 248)));
        body.addView(content, new FrameLayout.LayoutParams(-1, -1));
        shell.addView(body, new LinearLayout.LayoutParams(-1, 0, 1));

        TextView resize = text("◢", 16, Color.WHITE);
        resize.setGravity(Gravity.CENTER);
        resize.setBackgroundColor(themeColor("window_titlebar_color", Color.rgb(16, 35, 55)));
        shell.addView(resize, new LinearLayout.LayoutParams(-1, dp(20)));

        FrameLayout.LayoutParams params = new FrameLayout.LayoutParams(
            Math.min(dp(preferredWidth), Math.max(dp(260), getResources().getDisplayMetrics().widthPixels - dp(28))),
            Math.min(dp(preferredHeight), Math.max(dp(260), getResources().getDisplayMetrics().heightPixels - dp(180))),
            Gravity.TOP | Gravity.LEFT);
        params.leftMargin = dp(22 + (windowCount % 4) * 18);
        params.topMargin = dp(18 + (windowCount % 4) * 18);
        windowCount++;
        desktop.addView(shell, params);
        openWindows.add(shell);
        shell.bringToFront();

        Button taskButton = button(title);
        taskButton.setTextSize(11);
        taskButton.setTextColor(Color.WHITE);
        taskButton.setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.rgb(35, 59, 82)));
        if (taskbarWindows != null) taskbarWindows.addView(taskButton, new LinearLayout.LayoutParams(-2, dp(38)));
        windowButtons.put(shell, taskButton);
        taskButton.setOnClickListener(v -> {
            if (shell.getVisibility() == View.VISIBLE && shell.isShown()) shell.setVisibility(View.GONE);
            else { shell.setVisibility(View.VISIBLE); shell.bringToFront(); }
        });
        minimize.setOnClickListener(v -> shell.setVisibility(View.GONE));
        final FrameLayout.LayoutParams[] restore = new FrameLayout.LayoutParams[] {(FrameLayout.LayoutParams) shell.getLayoutParams()};
        final boolean[] maximized = new boolean[] {false};
        maximize.setOnClickListener(v -> {
            if (!maximized[0]) {
                FrameLayout.LayoutParams current = (FrameLayout.LayoutParams) shell.getLayoutParams();
                restore[0] = new FrameLayout.LayoutParams(current);
                FrameLayout.LayoutParams full = new FrameLayout.LayoutParams(-1, -1);
                shell.setLayoutParams(full);
                maximized[0] = true;
                maximize.setText("❐");
            } else {
                shell.setLayoutParams(new FrameLayout.LayoutParams(restore[0]));
                maximized[0] = false;
                maximize.setText("□");
            }
            shell.bringToFront();
        });
        close.setOnClickListener(v -> {
            desktop.removeView(shell);
            openWindows.remove(shell);
            Button running = windowButtons.remove(shell);
            if (running != null && taskbarWindows != null) taskbarWindows.removeView(running);
        });
        shell.setOnClickListener(v -> shell.bringToFront());

        titleBar.setOnTouchListener(new View.OnTouchListener() {
            float downX, downY;
            int startLeft, startTop;
            boolean moved;
            @Override public boolean onTouch(View v, MotionEvent e) {
                FrameLayout.LayoutParams lp = (FrameLayout.LayoutParams)shell.getLayoutParams();
                if (e.getAction() == MotionEvent.ACTION_DOWN) {
                    downX = e.getRawX(); downY = e.getRawY();
                    startLeft = lp.leftMargin; startTop = lp.topMargin; moved = false;
                    shell.bringToFront(); return true;
                }
                if (e.getAction() == MotionEvent.ACTION_MOVE) {
                    int dx = (int)(e.getRawX() - downX), dy = (int)(e.getRawY() - downY);
                    if (Math.abs(dx) + Math.abs(dy) > dp(3)) moved = true;
                    lp.leftMargin = Math.max(0, Math.min(desktop.getWidth() - shell.getWidth(), startLeft + dx));
                    lp.topMargin = Math.max(0, Math.min(desktop.getHeight() - dp(80), startTop + dy));
                    shell.setLayoutParams(lp); return true;
                }
                return e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL;
            }
        });

        resize.setOnTouchListener(new View.OnTouchListener() {
            float downX, downY;
            int startW, startH;
            @Override public boolean onTouch(View v, MotionEvent e) {
                FrameLayout.LayoutParams lp = (FrameLayout.LayoutParams)shell.getLayoutParams();
                if (e.getAction() == MotionEvent.ACTION_DOWN) {
                    downX = e.getRawX(); downY = e.getRawY();
                    startW = shell.getWidth(); startH = shell.getHeight(); shell.bringToFront(); return true;
                }
                if (e.getAction() == MotionEvent.ACTION_MOVE) {
                    lp.width = Math.max(dp(240), startW + (int)(e.getRawX() - downX));
                    lp.height = Math.max(dp(190), startH + (int)(e.getRawY() - downY));
                    lp.width = Math.min(lp.width, desktop.getWidth() - lp.leftMargin);
                    lp.height = Math.min(lp.height, desktop.getHeight() - lp.topMargin);
                    shell.setLayoutParams(lp); return true;
                }
                return true;
            }
        });
    }

    private LinearLayout appContent() {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(dp(12), dp(10), dp(12), dp(10));
        return box;
    }

    private void openFiles() {
        LinearLayout box = appContent();
        TextView path = text("Storage: " + osHome.getAbsolutePath(), 11, Color.DKGRAY);
        box.addView(path);
        LinearLayout actions = new LinearLayout(this);
        Button importFile = button("Import file");
        Button newFolder = button("New folder");
        actions.addView(importFile, new LinearLayout.LayoutParams(0, dp(44), 1));
        actions.addView(newFolder, new LinearLayout.LayoutParams(0, dp(44), 1));
        box.addView(actions);
        LinearLayout listing = new LinearLayout(this);
        listing.setOrientation(LinearLayout.VERTICAL);
        ScrollView scroll = new ScrollView(this); scroll.addView(listing);
        box.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1));
        Runnable refresh = () -> {
            listing.removeAllViews();
            File[] files = osHome.listFiles();
            if (files == null || files.length == 0) listing.addView(text("This folder is empty.", 13, Color.DKGRAY));
            else {
                java.util.Arrays.sort(files, (a,b) -> a.getName().compareToIgnoreCase(b.getName()));
                for (File f : files) {
                    Button row = button((f.isDirectory() ? "▣  " : "▤  ") + f.getName());
                    row.setGravity(Gravity.LEFT | Gravity.CENTER_VERTICAL);
                    listing.addView(row, new LinearLayout.LayoutParams(-1, dp(46)));
                    row.setOnClickListener(v -> {
                        if (f.isDirectory()) openFolder(f);
                        else if (f.getName().toLowerCase(Locale.ROOT).endsWith(".simple")) openSimpleApp(f);
                        else if (f.getName().toLowerCase(Locale.ROOT).endsWith(".txt")) openNotes(f);
                        else Toast.makeText(this, "File: " + f.getName(), Toast.LENGTH_SHORT).show();
                    });
                }
            }
        };
        refresh.run();
        importFile.setOnClickListener(v -> {
            Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
            i.setType("*/*"); i.addCategory(Intent.CATEGORY_OPENABLE);
            startActivityForResult(i, PICK_ANY_FILE);
        });
        newFolder.setOnClickListener(v -> prompt("Create folder", "Folder name", name -> {
            if (!name.trim().isEmpty()) { new File(osHome, safeName(name)).mkdirs(); refresh.run(); }
        }));
        addWindow("Files", box, 470, 510);
    }

    private void openFolder(File folder) {
        File[] children = folder.listFiles();
        StringBuilder listing = new StringBuilder(folder.getName()).append("\n\n");
        if (children != null) for (File child : children) listing.append(child.isDirectory() ? "[Folder] " : "").append(child.getName()).append("\n");
        showTextWindow("Folder · " + folder.getName(), listing.toString());
    }

    private void openNotes(File file) {
        LinearLayout box = appContent();
        EditText editor = new EditText(this);
        editor.setGravity(Gravity.TOP | Gravity.LEFT);
        editor.setTextColor(Color.BLACK);
        editor.setHint("Write something...");
        editor.setMinLines(8);
        if (file != null && file.isFile()) {
            try { editor.setText(readFile(file)); } catch (Exception e) { editor.setText(""); }
        }
        box.addView(editor, new LinearLayout.LayoutParams(-1, 0, 1));
        Button save = button("Save note");
        box.addView(save);
        save.setOnClickListener(v -> {
            try {
                File target = file;
                if (target == null) target = new File(osHome, "Note-" + System.currentTimeMillis() + ".txt");
                writeFile(target, editor.getText().toString());
                Toast.makeText(this, "Saved " + target.getName(), Toast.LENGTH_SHORT).show();
            } catch (Exception e) { Toast.makeText(this, "Save failed: " + e.getMessage(), Toast.LENGTH_LONG).show(); }
        });
        addWindow(file == null ? "Notes" : file.getName(), box, 460, 430);
    }

    private void openBrowser(String address) {
        LinearLayout box = appContent();
        EditText url = new EditText(this);
        url.setSingleLine(true); url.setText(address); url.setHint("https://example.com");
        box.addView(url);
        WebView web = new WebView(this);
        WebSettings settings = web.getSettings();
        settings.setJavaScriptEnabled(true); settings.setDomStorageEnabled(true);
        web.setBackgroundColor(Color.WHITE);
        box.addView(web, new LinearLayout.LayoutParams(-1, 0, 1));
        Button go = button("Go");
        box.addView(go);
        Runnable load = () -> {
            String target = url.getText().toString().trim();
            if (!target.matches("(?i)^https?://.*")) target = "https://" + target;
            web.loadUrl(target);
        };
        go.setOnClickListener(v -> load.run());
        url.setOnEditorActionListener((v, action, event) -> { load.run(); return true; });
        web.loadUrl(address);
        addWindow("Browser", box, 600, 560);
    }

    private void openTerminal() {
        LinearLayout box = appContent();
        TextView output = text("Simple OS terminal · type help\n", 12, Color.rgb(15, 30, 42));
        output.setTypeface(Typeface.MONOSPACE);
        ScrollView scroll = new ScrollView(this); scroll.addView(output);
        box.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1));
        EditText input = new EditText(this);
        input.setSingleLine(true); input.setHint("Enter a command...");
        box.addView(input);
        Button run = button("Run");
        box.addView(run);
        Runnable execute = () -> {
            String command = input.getText().toString().trim(); input.setText("");
            if (command.isEmpty()) return;
            output.append("> " + command + "\n");
            String lower = command.toLowerCase(Locale.ROOT);
            if (lower.equals("help")) output.append("help · time · pwd · ls · mkdir NAME · echo TEXT · clear · exit\n");
            else if (lower.equals("time")) output.append(DateFormat.getDateTimeInstance().format(new Date()) + "\n");
            else if (lower.equals("pwd")) output.append(osHome.getAbsolutePath() + "\n");
            else if (lower.equals("ls") || lower.equals("dir")) {
                File[] files = osHome.listFiles();
                if (files != null) for (File f : files) output.append((f.isDirectory() ? "[DIR] " : "") + f.getName() + "\n");
            } else if (lower.startsWith("mkdir ")) {
                File folder = new File(osHome, safeName(command.substring(6)));
                output.append(folder.mkdirs() ? "Folder created.\n" : "Could not create folder.\n");
            } else if (lower.startsWith("echo ")) output.append(command.substring(5) + "\n");
            else if (lower.equals("clear")) output.setText("");
            else if (lower.equals("exit")) output.append("Close this window with ×.\n");
            else output.append("Unknown command. Type help.\n");
        };
        run.setOnClickListener(v -> execute.run());
        input.setOnEditorActionListener((v, action, event) -> { execute.run(); return true; });
        addWindow("Terminal", box, 490, 420);
    }


    private void openSmail() {
        String token = SimpleOSSession.getAccessToken(this);
        String userId = SimpleOSSession.getUserId(this);
        if (token == null || token.isEmpty() || userId == null || userId.isEmpty()) {
            new AlertDialog.Builder(this).setTitle("Smail")
                .setMessage("Sign in to Simple Accounts to use Smail.")
                .setPositiveButton("Sign in", (d,w) -> showAccountDialog()).setNegativeButton("Cancel", null).show();
            return;
        }
        LinearLayout box = appContent();
        TextView heading = text("Smail inbox · username@smail.simple", 13, Color.DKGRAY);
        box.addView(heading);
        LinearLayout actions = new LinearLayout(this);
        Button compose = button("Compose");
        Button refresh = button("Refresh");
        actions.addView(compose, new LinearLayout.LayoutParams(0, dp(44), 1));
        actions.addView(refresh, new LinearLayout.LayoutParams(0, dp(44), 1));
        box.addView(actions);
        LinearLayout listing = new LinearLayout(this);
        listing.setOrientation(LinearLayout.VERTICAL);
        ScrollView scroll = new ScrollView(this);
        scroll.addView(listing);
        box.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1));
        Runnable load = () -> new Thread(() -> {
            try {
                org.json.JSONArray messages = SimpleOSBackend.getInbox(token, userId);
                runOnUiThread(() -> {
                    listing.removeAllViews();
                    if (messages.length() == 0) listing.addView(text("Your inbox is empty.", 13, Color.DKGRAY));
                    for (int i = 0; i < messages.length(); i++) {
                        JSONObject message = messages.optJSONObject(i);
                        if (message == null) continue;
                        String subject = message.optString("subject", "(no subject)");
                        String senderId = message.optString("sender_id", "");
                        String messageId = message.optString("id", "");
                        boolean unread = message.isNull("read_at");
                        Button row = button((unread ? "●  " : "○  ") + subject + "\nFrom: " + senderId.substring(0, Math.min(8, senderId.length())));
                        row.setGravity(Gravity.LEFT | Gravity.CENTER_VERTICAL);
                        listing.addView(row, new LinearLayout.LayoutParams(-1, dp(58)));
                        row.setOnClickListener(v -> new Thread(() -> {
                            try {
                                JSONObject sender = SimpleOSBackend.getProfile(token, senderId);
                                if (unread) SimpleOSBackend.markSmailRead(token, userId, messageId);
                                String detail = "From: " + sender.optString("smail_address", sender.optString("username", "Simple Account"))
                                    + "\nSubject: " + subject + "\n\n" + message.optString("body", "");
                                runOnUiThread(() -> showTextWindow("Smail · " + subject, detail));
                            } catch (Exception e) {
                                String error = e.getMessage() == null ? "Could not open message." : e.getMessage();
                                runOnUiThread(() -> Toast.makeText(this, error, Toast.LENGTH_LONG).show());
                            }
                        }, "Smail-Read").start());
                    }
                });
            } catch (Exception e) {
                String error = e.getMessage() == null ? "Could not load Smail." : e.getMessage();
                runOnUiThread(() -> Toast.makeText(this, error, Toast.LENGTH_LONG).show());
            }
        }, "Smail-Inbox").start();
        compose.setOnClickListener(v -> showComposeSmail(token, userId, load));
        refresh.setOnClickListener(v -> load.run());
        load.run();
        addWindow("Smail", box, 500, 520);
    }

    private void showComposeSmail(String token, String userId, Runnable refreshInbox) {
        LinearLayout form = new LinearLayout(this);
        form.setOrientation(LinearLayout.VERTICAL);
        form.setPadding(dp(18), dp(8), dp(18), 0);
        EditText recipient = new EditText(this);
        recipient.setSingleLine(true);
        recipient.setHint("Recipient username");
        form.addView(recipient);
        EditText subject = new EditText(this);
        subject.setSingleLine(true);
        subject.setHint("Subject");
        form.addView(subject);
        EditText body = new EditText(this);
        body.setGravity(Gravity.TOP | Gravity.LEFT);
        body.setMinLines(5);
        body.setHint("Write your Smail message...");
        form.addView(body);
        AlertDialog dialog = new AlertDialog.Builder(this).setTitle("New Smail")
            .setView(form).setNegativeButton("Cancel", null).setPositiveButton("Send", null).create();
        dialog.setOnShowListener(ignored -> dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v -> {
            String to = recipient.getText().toString().trim().toLowerCase(Locale.ROOT);
            String title = subject.getText().toString().trim();
            String message = body.getText().toString();
            if (!to.matches("[a-z0-9_]{3,24}") || message.trim().isEmpty()) {
                Toast.makeText(this, "Enter a valid username and a message.", Toast.LENGTH_LONG).show();
                return;
            }
            dialog.dismiss();
            new Thread(() -> {
                try {
                    JSONObject profile = SimpleOSBackend.findProfileByUsername(token, to);
                    SimpleOSBackend.sendSmail(token, userId, profile.getString("id"), title, message);
                    runOnUiThread(() -> {
                        Toast.makeText(this, "Smail sent to " + profile.optString("smail_address", to + "@smail.simple"), Toast.LENGTH_LONG).show();
                        refreshInbox.run();
                    });
                } catch (Exception e) {
                    String error = e.getMessage() == null ? "Smail could not be sent." : e.getMessage();
                    runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Smail").setMessage(error).setPositiveButton("OK", null).show());
                }
            }, "Smail-Send").start();
        }));
        dialog.show();
    }

    private void openSettings() {
        LinearLayout box = appContent();
        String username = getSharedPreferences("simpleos_setup", MODE_PRIVATE).getString("username", "");
        String smail = username.isEmpty() ? "Not signed in" : username + "@smail.simple";
        TextView info = text("Simple OS\n\nRuns inside the Simple app.\nAccount: " + smail +
            "\n\nOS files: " + osHome.getAbsolutePath() +
            "\n\nYour files in user/ are preserved when OS ZIP updates are installed.\n\nWindows-style windows: drag the title bar, — minimizes, × closes, and drag the bottom edge to resize.", 13, Color.DKGRAY);
        box.addView(info);
        Button account = button(username.isEmpty() ? "Sign in / Create Simple Account" : "Manage Simple Account");
        box.addView(account);
        account.setOnClickListener(v -> showAccountDialog());
        if (!username.isEmpty()) {
            Button signOut = button("Sign out of Simple Accounts");
            box.addView(signOut);
            signOut.setOnClickListener(v -> new AlertDialog.Builder(this).setTitle("Sign out")
                .setMessage("Sign out of Simple Accounts on this device?")
                .setPositiveButton("Sign out", (d,w) -> {
                    SimpleOSSession.clear(this);
                    getSharedPreferences("simpleos_setup", MODE_PRIVATE).edit().remove("username").apply();
                    Toast.makeText(this, "Signed out.", Toast.LENGTH_SHORT).show();
                    openSettings();
                }).setNegativeButton("Cancel", null).show());
        }
        Button sync = button("Sync Simple OS settings");
        box.addView(sync);
        sync.setOnClickListener(v -> syncPreferences());
        Button osUpdate = button("Check for Simple OS ZIP updates");
        box.addView(osUpdate);
        osUpdate.setOnClickListener(v -> checkForOsUpdates());
        Button open = button("Import a .simple app");
        box.addView(open);
        open.setOnClickListener(v -> pickSimpleApp());
        Button apkUpdate = button("Check for Simple Android APK updates");
        box.addView(apkUpdate);
        apkUpdate.setOnClickListener(v -> checkForUpdates());
        addWindow("Settings", box, 460, 560);
    }


    private void showSetupWizard() {
        LinearLayout page = new LinearLayout(this);
        page.setOrientation(LinearLayout.VERTICAL);
        page.setGravity(Gravity.CENTER);
        page.setPadding(dp(28), dp(28), dp(28), dp(28));
        page.setBackgroundColor(BG);
        TextView logo = text("SIMPLE OS", 30, Color.WHITE);
        logo.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        page.addView(logo);
        TextView heading = text("Welcome to your desktop", 21, Color.WHITE);
        heading.setPadding(0, dp(18), 0, dp(8));
        page.addView(heading);
        TextView description = text("Let's set up your space. Your files stay on this device. You can connect Simple Accounts now or later.", 14, Color.LTGRAY);
        page.addView(description);
        EditText name = new EditText(this);
        name.setSingleLine(true);
        name.setHint("What should Simple call you?");
        name.setTextColor(Color.WHITE);
        name.setHintTextColor(Color.LTGRAY);
        name.setPadding(dp(12), dp(8), dp(12), dp(8));
        page.addView(name, new LinearLayout.LayoutParams(-1, dp(54)));
        Button account = button("Sign in / Create Simple Account");
        page.addView(account);
        account.setOnClickListener(v -> showAccountDialog());
        Button finish = button("Continue to Simple OS");
        page.addView(finish);
        finish.setOnClickListener(v -> {
            String display = name.getText().toString().trim();
            getSharedPreferences("simpleos_setup", MODE_PRIVATE).edit()
                .putString("display_name", display).apply();
            String refresh = SimpleOSSession.getRefreshToken(this);
            String userId = SimpleOSSession.getUserId(this);
            if (refresh == null || refresh.isEmpty() || userId == null || userId.isEmpty()) {
                new AlertDialog.Builder(this).setTitle("Simple Account required")
                    .setMessage("Sign in to download the latest SimpleOS desktop ZIP. The desktop is no longer bundled inside the APK.")
                    .setPositiveButton("Sign in", (d,w) -> showAccountDialog()).setNegativeButton("Cancel", null).show();
                return;
            }
            checkForOsUpdates();
        });
        setContentView(page);
    }

    private void showAccountDialog() {
        LinearLayout form = new LinearLayout(this);
        form.setOrientation(LinearLayout.VERTICAL);
        form.setPadding(dp(20), dp(8), dp(20), 0);
        EditText username = new EditText(this);
        username.setSingleLine(true);
        username.setHint("Username (3–24 letters, numbers, _)");
        form.addView(username);
        EditText password = new EditText(this);
        password.setSingleLine(true);
        password.setHint("Password");
        password.setInputType(android.text.InputType.TYPE_CLASS_TEXT | android.text.InputType.TYPE_TEXT_VARIATION_PASSWORD);
        form.addView(password);
        AlertDialog dialog = new AlertDialog.Builder(this).setTitle("Simple Accounts")
            .setMessage("Create a Simple Account with a username and password. Your internal Smail address is username@smail.simple; it is not an external email inbox.")
            .setView(form).setNegativeButton("Cancel", null)
            .setNeutralButton("Create account", null).setPositiveButton("Sign in", null).create();
        dialog.setOnShowListener(ignored -> {
            dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v ->
                authenticateAccount(username.getText().toString(), password.getText().toString(), false, dialog));
            dialog.getButton(AlertDialog.BUTTON_NEUTRAL).setOnClickListener(v ->
                authenticateAccount(username.getText().toString(), password.getText().toString(), true, dialog));
        });
        dialog.show();
    }

    private void authenticateAccount(String rawUsername, String password, boolean create, AlertDialog dialog) {
        String username = rawUsername.trim().toLowerCase(Locale.ROOT);
        if (!username.matches("[a-z0-9_]{3,24}") || password.length() < 8) {
            Toast.makeText(this, "Use a 3–24 character username and a password of at least 8 characters.", Toast.LENGTH_LONG).show();
            return;
        }
        dialog.dismiss();
        Toast.makeText(this, create ? "Creating Simple Account..." : "Signing in...", Toast.LENGTH_SHORT).show();
        new Thread(() -> {
            try {
                JSONObject result = create ? SimpleOSBackend.signUp(username, password) : SimpleOSBackend.signIn(username, password);
                JSONObject user = result.optJSONObject("user");
                String access = result.optString("access_token", "");
                String refresh = result.optString("refresh_token", "");
                if (access.isEmpty() || user == null) {
                    runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Simple Accounts")
                        .setMessage("The account service did not return a signed-in session. Try signing in again. If this keeps happening, contact the Simple Accounts administrator.")
                        .setPositiveButton("OK", null).show());
                    return;
                }
                SimpleOSSession.save(this, access, refresh, user.optString("id", ""));
                getSharedPreferences("simpleos_setup", MODE_PRIVATE).edit().putString("username", username).apply();
                JSONObject profile = SimpleOSBackend.getProfile(access, user.optString("id", ""));
                JSONObject cloudSettings = SimpleOSBackend.loadPreferences(access, user.optString("id", ""));
                String cloudDisplayName = cloudSettings.optString("display_name", "");
                if (!cloudDisplayName.isEmpty()) getSharedPreferences("simpleos_setup", MODE_PRIVATE).edit().putString("display_name", cloudDisplayName).apply();
                String address = profile.optString("smail_address", username + "@smail.simple");
                runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Signed in")
                    .setMessage("Connected to Simple Accounts as " + address).setPositiveButton("OK", null).show());
                syncPreferences();
            } catch (Exception e) {
                String message = e.getMessage() == null ? "Account request failed." : e.getMessage();
                runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Simple Accounts")
                    .setMessage(message).setPositiveButton("OK", null).show());
            }
        }, "SimpleOS-Auth").start();
    }

    private void syncPreferences() {
        String token = SimpleOSSession.getAccessToken(this);
        if (token == null || token.isEmpty()) {
            Toast.makeText(this, "Sign in to Simple Accounts first.", Toast.LENGTH_SHORT).show();
            return;
        }
        new Thread(() -> {
            try {
                String display = getSharedPreferences("simpleos_setup", MODE_PRIVATE).getString("display_name", "");
                JSONObject settings = new JSONObject();
                settings.put("display_name", display);
                settings.put("os_version", getInstalledOsVersion());
                SimpleOSBackend.savePreferences(token, SimpleOSSession.getUserId(this), settings);
                runOnUiThread(() -> Toast.makeText(this, "Simple OS settings synced.", Toast.LENGTH_SHORT).show());
            } catch (Exception e) {
                String message = e.getMessage() == null ? "Settings sync failed." : e.getMessage();
                runOnUiThread(() -> Toast.makeText(this, message, Toast.LENGTH_LONG).show());
            }
        }, "SimpleOS-Sync").start();
    }

    private String getInstalledOsVersion() {
        try {
            File installed = new File(osHome, "installed-os.json");
            if (installed.isFile()) return new JSONObject(readFile(installed)).optString("version", "1.0.0");
        } catch (Exception ignored) { }
        return "1.0.0";
    }

    private void checkForOsUpdates() {
        String refreshToken = SimpleOSSession.getRefreshToken(this);
        String userId = SimpleOSSession.getUserId(this);
        if (refreshToken == null || refreshToken.isEmpty() || userId == null || userId.isEmpty()) {
            new AlertDialog.Builder(this).setTitle("Sign in required")
                .setMessage("Sign in to Simple Accounts to check for Simple OS ZIP updates.")
                .setPositiveButton("Sign in", (d,w) -> showAccountDialog()).setNegativeButton("Cancel", null).show();
            return;
        }
        Toast.makeText(this, "Refreshing Simple Accounts and checking OS updates...", Toast.LENGTH_SHORT).show();
        new Thread(() -> {
            try {
                // Refresh first: access tokens are short-lived, and refresh tokens rotate.
                JSONObject session = SimpleOSBackend.refreshSession(refreshToken);
                String token = session.getString("access_token");
                String nextRefresh = session.getString("refresh_token");
                JSONObject refreshedUser = session.optJSONObject("user");
                String refreshedUserId = refreshedUser == null ? userId : refreshedUser.optString("id", userId);
                SimpleOSSession.save(this, token, nextRefresh, refreshedUserId);

                SimpleOSBackend.syncLatestOsRelease(token);
                JSONObject release = SimpleOSBackend.latestOsRelease(token);
                if (release == null) throw new Exception("No published Simple OS ZIP update is available yet.");
                int latestCode = release.optInt("version_code", 0);
                int minAppCode = release.optInt("min_app_version_code", 0);
                int currentAppCode = getPackageManager().getPackageInfo(getPackageName(), 0).versionCode;
                if (currentAppCode < minAppCode) throw new Exception("This Simple OS package needs a newer Simple Android app. Update the APK first.");
                int installedCode = 0;
                try { installedCode = new JSONObject(readFile(new File(osHome, "installed-os.json"))).optInt("version_code", 0); } catch (Exception ignored) { }
                if (latestCode <= installedCode) {
                    runOnUiThread(() -> Toast.makeText(this, "Simple OS is up to date.", Toast.LENGTH_LONG).show());
                    return;
                }
                String packagePath = release.getString("package_path");
                if (packagePath.startsWith("/") || packagePath.contains("..") || packagePath.contains("\\\\")) throw new Exception("The release package path is invalid.");
                File zip = new File(getCacheDir(), "simple-os-update.zip");
                SimpleOSBackend.downloadOsPackage(token, packagePath, zip);
                long expectedSize = release.optLong("package_size", 0);
                if (expectedSize > 0 && zip.length() != expectedSize) throw new Exception("Downloaded ZIP size does not match the published release record.");
                String actualHash = sha256(zip);
                if (!actualHash.equalsIgnoreCase(release.getString("sha256"))) throw new Exception("ZIP checksum verification failed. Nothing was installed.");
                installOsZip(zip, release);
                runOnUiThread(() -> {
                    SharedPreferences setup = getSharedPreferences("simpleos_setup", MODE_PRIVATE);
                    if (!setup.getBoolean("setup_complete", false)) {
                        setup.edit().putBoolean("setup_complete", true).apply();
                        Toast.makeText(this, "Downloaded SimpleOS " + release.optString("version") + ".", Toast.LENGTH_LONG).show();
                        buildDesktop();
                    } else {
                        new AlertDialog.Builder(this).setTitle("Simple OS updated")
                            .setMessage("Installed Simple OS " + release.optString("version") + ". Your user files were kept.")
                            .setPositiveButton("Restart desktop", (d,w) -> recreate()).show();
                    }
                });
            } catch (Exception e) {
                String message = e.getMessage() == null ? "OS update failed." : e.getMessage();
                if (message.toLowerCase(Locale.ROOT).contains("refresh token")
                        || message.toLowerCase(Locale.ROOT).contains("session")) {
                    final String signInMessage = "Your Simple Accounts session could not be refreshed. Please sign in again. " + message;
                    runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Sign in required")
                        .setMessage(signInMessage).setPositiveButton("Sign in", (d,w) -> showAccountDialog())
                        .setNegativeButton("Cancel", null).show());
                } else {
                    final String errorMessage = message;
                    runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Simple OS update")
                        .setMessage(errorMessage).setPositiveButton("OK", null).show());
                }
            }
        }, "SimpleOS-ZIP-Updater").start();
    }
    private String sha256(File file) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        try (InputStream in = new FileInputStream(file)) {
            byte[] buffer = new byte[16384]; int n;
            while ((n = in.read(buffer)) > 0) digest.update(buffer, 0, n);
        }
        StringBuilder out = new StringBuilder();
        for (byte b : digest.digest()) out.append(String.format(Locale.ROOT, "%02x", b & 0xff));
        return out.toString();
    }

    private void installOsZip(File zip, JSONObject release) throws Exception {
        File staging = new File(getCacheDir(), "simpleos-stage-" + System.currentTimeMillis());
        if (!staging.mkdirs()) throw new Exception("Could not create update staging folder.");
        int entries = 0; long totalBytes = 0;
        try (ZipInputStream in = new ZipInputStream(new FileInputStream(zip))) {
            ZipEntry entry;
            while ((entry = in.getNextEntry()) != null) {
                if (++entries > 2000) throw new Exception("OS package contains too many files.");
                String name = entry.getName().replace("\\", "/");
                if (name.startsWith("/") || name.matches("(?i)^[a-z]:.*") || name.contains("../") || name.equals("..")) throw new Exception("Unsafe path in OS ZIP.");
                if (!(name.equals("manifest.json") || name.startsWith("desktop/") || name.startsWith("system/") || name.startsWith("apps/") || name.startsWith("defaults/") || name.startsWith("resources/") || name.startsWith("themes/"))) {
                    throw new Exception("Unexpected OS package path: " + name);
                }
                File target = new File(staging, name).getCanonicalFile();
                if (!target.getPath().startsWith(staging.getCanonicalPath() + File.separator) && !target.equals(staging)) throw new Exception("Unsafe OS package path.");
                if (entry.isDirectory()) target.mkdirs();
                else {
                    File parent = target.getParentFile(); if (parent != null) parent.mkdirs();
                    try (FileOutputStream out = new FileOutputStream(target)) {
                        byte[] buffer = new byte[8192]; int n;
                        while ((n = in.read(buffer)) > 0) {
                            totalBytes += n;
                            if (totalBytes > 100L * 1024L * 1024L) throw new Exception("OS package expands beyond 100 MB.");
                            out.write(buffer, 0, n);
                        }
                    }
                }
                in.closeEntry();
            }
            File manifestFile = new File(staging, "manifest.json");
            if (!manifestFile.isFile()) throw new Exception("OS ZIP is missing manifest.json.");
            JSONObject manifest = new JSONObject(readFile(manifestFile));
            if (!"SIMPLE_OS_PACKAGE".equals(manifest.optString("format"))) throw new Exception("Unsupported Simple OS ZIP format.");
            if (manifest.optInt("version_code", -1) != release.optInt("version_code", -2)) throw new Exception("ZIP version does not match the published release record.");
            if (!manifest.optString("version").equals(release.optString("version"))) throw new Exception("ZIP version name does not match the published release record.");
            String[] managed = {"desktop", "system", "apps", "defaults", "resources", "themes"};
            for (String dir : managed) if (!new File(staging, dir).isDirectory()) throw new Exception("OS ZIP is missing " + dir + "/.");
            File backup = new File(osHome, "backups/" + System.currentTimeMillis());
            for (String dir : managed) {
                File current = new File(osHome, dir);
                if (current.exists()) copyDirectory(current, new File(backup, dir));
            }
            try {
                for (String dir : managed) {
                    File incoming = new File(staging, dir);
                    File target = new File(osHome, dir);
                    deleteDirectory(target);
                    copyDirectory(incoming, target);
                }
                writeFile(new File(osHome, "installed-os.json"), manifest.toString(2));
            } catch (Exception installError) {
                for (String dir : managed) {
                    File target = new File(osHome, dir);
                    deleteDirectory(target);
                    File saved = new File(backup, dir);
                    if (saved.exists()) copyDirectory(saved, target);
                }
                throw installError;
            }
        } finally {
            deleteDirectory(staging);
            zip.delete();
        }
    }

    private void copyDirectory(File source, File target) throws Exception {
        if (source.isDirectory()) {
            if (!target.exists() && !target.mkdirs()) throw new Exception("Could not create " + target.getName());
            File[] children = source.listFiles();
            if (children != null) for (File child : children) copyDirectory(child, new File(target, child.getName()));
        } else {
            File parent = target.getParentFile(); if (parent != null) parent.mkdirs();
            try (InputStream in = new FileInputStream(source); OutputStream out = new FileOutputStream(target)) {
                byte[] buffer = new byte[8192]; int n; while ((n = in.read(buffer)) > 0) out.write(buffer, 0, n);
            }
        }
    }

    private void deleteDirectory(File file) {
        if (file == null || !file.exists()) return;
        File[] children = file.listFiles();
        if (children != null) for (File child : children) deleteDirectory(child);
        file.delete();
    }

    private void checkForUpdates() {
        if (android.os.Build.VERSION.SDK_INT >= 26 && !getPackageManager().canRequestPackageInstalls()) {
            new AlertDialog.Builder(this).setTitle("Allow Simple updates")
                .setMessage("Android requires permission before Simple can request an APK update. You can enable Allow from this source, then return and check again.")
                .setPositiveButton("Open Android setting", (d,w) -> {
                    Intent settings = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:" + getPackageName()));
                    startActivity(settings);
                }).setNegativeButton("Cancel", null).show();
            return;
        }
        Toast.makeText(this, "Checking the latest Simple release...", Toast.LENGTH_SHORT).show();
        new Thread(() -> {
            HttpURLConnection connection = null;
            try {
                connection = (HttpURLConnection)new URL("https://api.github.com/repos/kennymonster454/simple/releases/latest").openConnection();
                connection.setConnectTimeout(15000); connection.setReadTimeout(20000);
                connection.setRequestProperty("User-Agent", "Simple-Android");
                connection.setRequestProperty("Accept", "application/vnd.github+json");
                if (connection.getResponseCode() != 200) throw new Exception("GitHub release check returned HTTP " + connection.getResponseCode());
                StringBuilder json = new StringBuilder();
                try (BufferedReader reader = new BufferedReader(new InputStreamReader(connection.getInputStream(), StandardCharsets.UTF_8))) {
                    String line; while ((line = reader.readLine()) != null) json.append(line);
                }
                JSONObject release = new JSONObject(json.toString());
                org.json.JSONArray assets = release.optJSONArray("assets");
                String download = null, assetName = null;
                if (assets != null) for (int i=0; i<assets.length(); i++) {
                    JSONObject asset = assets.getJSONObject(i);
                    String name = asset.optString("name", "");
                    if (name.toLowerCase(Locale.ROOT).endsWith(".apk") && name.startsWith("Simple-Android-")) {
                        download = asset.optString("browser_download_url", null);
                        assetName = name;
                        break;
                    }
                }
                if (download == null) throw new Exception("The latest GitHub release does not contain a Simple Android APK yet.");
                final String apkUrl = download, apkName = assetName;
                runOnUiThread(() -> Toast.makeText(this, "Downloading " + apkName + "...", Toast.LENGTH_LONG).show());
                URL apk = new URL(apkUrl);
                HttpURLConnection apkConnection = (HttpURLConnection)apk.openConnection();
                apkConnection.setConnectTimeout(20000); apkConnection.setReadTimeout(60000);
                apkConnection.setRequestProperty("User-Agent", "Simple-Android");
                if (apkConnection.getResponseCode() != 200) throw new Exception("APK download failed with HTTP " + apkConnection.getResponseCode());
                PackageInstaller installer = getPackageManager().getPackageInstaller();
                PackageInstaller.SessionParams params = new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL);
                params.setAppPackageName("com.kenny.simple");
                int sessionId = installer.createSession(params);
                try (PackageInstaller.Session session = installer.openSession(sessionId);
                     InputStream in = apkConnection.getInputStream();
                     OutputStream out = session.openWrite("simple-update.apk", 0, apkConnection.getContentLengthLong())) {
                    byte[] buffer = new byte[16384]; int count;
                    while ((count = in.read(buffer)) > 0) out.write(buffer, 0, count);
                    session.fsync(out);
                    Intent callback = new Intent(this, InstallStatusReceiver.class);
                    callback.setAction(InstallStatusReceiver.ACTION_INSTALL_STATUS);
                    PendingIntent pending = PendingIntent.getBroadcast(this, sessionId, callback,
                        PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_MUTABLE);
                    session.commit(pending.getIntentSender());
                } finally {
                    apkConnection.disconnect();
                }
                runOnUiThread(() -> Toast.makeText(this, "APK downloaded. Android will show its install confirmation.", Toast.LENGTH_LONG).show());
            } catch (Exception e) {
                String message = e.getMessage() == null ? "Update check failed." : e.getMessage();
                runOnUiThread(() -> new AlertDialog.Builder(this).setTitle("Simple update")
                    .setMessage(message).setPositiveButton("OK", null).show());
            } finally {
                if (connection != null) connection.disconnect();
            }
        }, "SimpleOS-APK-Updater").start();
    }

    private void pickSimpleApp() {
        Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        i.setType("*/*"); i.addCategory(Intent.CATEGORY_OPENABLE);
        startActivityForResult(i, PICK_SIMPLE_APP);
    }

    private void openSimpleApp(File file) {
        try {
            JSONObject app = new JSONObject(readFile(file));
            launchSimplePackage(app, file.getName());
        } catch (Exception e) {
            Toast.makeText(this, "This .simple file is not a valid app package.", Toast.LENGTH_LONG).show();
        }
    }

    private void launchSimplePackage(JSONObject app, String fallbackName) throws Exception {
        String format = app.optString("format", "SIMPLE_APP");
        if (!"SIMPLE_APP".equalsIgnoreCase(format) && !"simple".equalsIgnoreCase(format)) {
            throw new Exception("Unsupported .simple package format.");
        }
        String title = app.optString("name", app.optString("title", fallbackName));
        String type = app.optString("type", "html");
        String entry = app.optString("entry", app.optString("html", app.optString("content", "")));
        if (entry.trim().isEmpty()) throw new Exception("The app package has no entry content.");
        if ("text".equalsIgnoreCase(type)) {
            showTextWindow(title, entry);
        } else {
            WebView web = new WebView(this);
            WebSettings settings = web.getSettings();
            settings.setJavaScriptEnabled(true); settings.setDomStorageEnabled(true);
            web.loadDataWithBaseURL("https://simple.local/", entry, "text/html", "UTF-8", null);
            addWindow(title, web, 620, 560);
        }
    }

    private void showTextWindow(String title, String value) {
        ScrollView scroll = new ScrollView(this);
        TextView content = text(value, 13, Color.DKGRAY);
        content.setPadding(dp(14), dp(14), dp(14), dp(14));
        scroll.addView(content);
        addWindow(title, scroll, 440, 390);
    }

    private void prompt(String title, String hint, java.util.function.Consumer<String> done) {
        EditText input = new EditText(this); input.setHint(hint);
        new AlertDialog.Builder(this).setTitle(title).setView(input)
            .setPositiveButton("Create", (d,w) -> done.accept(input.getText().toString()))
            .setNegativeButton("Cancel", null).show();
    }

    private String safeName(String value) {
        String cleaned = value.trim().replaceAll("[\\\\/:*?\"<>|]", "_");
        return cleaned.isEmpty() ? "New Folder" : cleaned;
    }

    private String readFile(File file) throws Exception {
        ByteArrayOutputStreamCompat out = new ByteArrayOutputStreamCompat();
        try (InputStream in = new FileInputStream(file)) {
            byte[] buffer = new byte[8192]; int n;
            while ((n = in.read(buffer)) > 0) out.write(buffer, 0, n);
        }
        return out.toStringUtf8();
    }

    private void writeFile(File file, String value) throws Exception {
        File parent = file.getParentFile();
        if (parent != null && !parent.exists()) parent.mkdirs();
        try (FileOutputStream out = new FileOutputStream(file)) {
            out.write(value.getBytes(StandardCharsets.UTF_8));
        }
    }

    @Override protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (resultCode != RESULT_OK || data == null || data.getData() == null) return;
        Uri uri = data.getData();
        try {
            if (requestCode == PICK_SIMPLE_APP) {
                String packageText = readUri(uri);
                JSONObject app = new JSONObject(packageText);
                launchSimplePackage(app, uri.getLastPathSegment() == null ? "Imported app" : uri.getLastPathSegment());
            } else if (requestCode == PICK_ANY_FILE) {
                String name = uri.getLastPathSegment() == null ? "Imported file" : uri.getLastPathSegment();
                String clean = safeName(name);
                File userRoot = new File(osHome, "user");
                File target = new File(userRoot, clean);
                try (InputStream in = getContentResolver().openInputStream(uri);
                     OutputStream out = new FileOutputStream(target)) {
                    if (in == null) throw new Exception("The selected file could not be opened.");
                    byte[] buffer = new byte[8192]; int n;
                    while ((n = in.read(buffer)) > 0) out.write(buffer, 0, n);
                }
                Toast.makeText(this, "Imported " + clean, Toast.LENGTH_SHORT).show();
                if (desktopWebView != null) desktopWebView.evaluateJavascript("window.dispatchEvent(new Event('simple-files-updated'))", null);
            }
        } catch (Exception e) {
            Toast.makeText(this, "Could not open file: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }
    }

    private String readUri(Uri uri) throws Exception {
        StringBuilder result = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(getContentResolver().openInputStream(uri), StandardCharsets.UTF_8))) {
            String line;
            while ((line = reader.readLine()) != null) result.append(line).append('\n');
        }
        return result.toString();
    }

    private static class ByteArrayOutputStreamCompat extends java.io.ByteArrayOutputStream {
        String toStringUtf8() throws Exception { return new String(toByteArray(), "UTF-8"); }
    }
}
