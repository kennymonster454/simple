package com.kenny.simple;

import android.content.Context;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/** Public-client Supabase REST access. No service-role credentials are shipped in the app. */
public final class SimpleOSBackend {
    private static final String BASE_URL = "https://pyleeeggsntzkgqzvrxi.supabase.co";
    private static final String API_KEY = "sb_publishable_aGhuVFqm5TM5RzTpNiEHxw_FxBde1UF";
    private SimpleOSBackend() {}

    private static String encode(String value) throws Exception {
        return URLEncoder.encode(value, "UTF-8").replace("+", "%20");
    }

    private static String request(String path, String method, String token, JSONObject body, String prefer) throws Exception {
        HttpURLConnection c = (HttpURLConnection)new URL(BASE_URL + path).openConnection();
        c.setRequestMethod(method);
        c.setConnectTimeout(15000);
        c.setReadTimeout(30000);
        c.setRequestProperty("apikey", API_KEY);
        c.setRequestProperty("Authorization", "Bearer " + (token == null || token.isEmpty() ? API_KEY : token));
        c.setRequestProperty("Accept", "application/json");
        if (prefer != null) c.setRequestProperty("Prefer", prefer);
        if (body != null) {
            c.setDoOutput(true);
            c.setRequestProperty("Content-Type", "application/json; charset=utf-8");
            try (java.io.OutputStream out = c.getOutputStream()) {
                out.write(body.toString().getBytes(StandardCharsets.UTF_8));
            }
        }
        int status = c.getResponseCode();
        InputStream stream = status >= 200 && status < 300 ? c.getInputStream() : c.getErrorStream();
        StringBuilder result = new StringBuilder();
        if (stream != null) {
            try (InputStream in = stream) {
                byte[] buffer = new byte[8192]; int n;
                while ((n = in.read(buffer)) > 0) result.append(new String(buffer, 0, n, StandardCharsets.UTF_8));
            }
        }
        c.disconnect();
        if (status < 200 || status >= 300) {
            String message = result.toString();
            try {
                JSONObject error = new JSONObject(message);
                message = error.optString("msg", error.optString("message", error.optString("error_description", error.optString("error", message))));
            } catch (Exception ignored) { }
            throw new Exception("Supabase (" + status + "): " + message);
        }
        return result.toString();
    }

    private static String authEmail(String username) {
        return username.toLowerCase(java.util.Locale.ROOT) + "@pyleeeggsntzkgqzvrxi.supabase.co";
    }

    public static JSONObject signUp(String username, String password) throws Exception {
        JSONObject body = new JSONObject();
        body.put("username", username);
        body.put("password", password);
        request("/functions/v1/create-simple-account", "POST", null, body, null);
        return signIn(username, password);
    }

    public static JSONObject signIn(String username, String password) throws Exception {
        JSONObject body = new JSONObject();
        body.put("email", authEmail(username));
        body.put("password", password);
        return new JSONObject(request("/auth/v1/token?grant_type=password", "POST", null, body, null));
    }

    public static JSONObject getProfile(String token, String userId) throws Exception {
        String path = "/rest/v1/profiles?select=username,smail_address,display_name&id=eq." + encode(userId) + "&limit=1";
        JSONArray rows = new JSONArray(request(path, "GET", token, null, null));
        if (rows.length() == 0) throw new Exception("Your Simple profile has not been created yet.");
        return rows.getJSONObject(0);
    }

    public static void savePreferences(String token, String userId, JSONObject settings) throws Exception {
        JSONObject body = new JSONObject();
        body.put("user_id", userId);
        body.put("settings", settings);
        request("/rest/v1/user_preferences?on_conflict=user_id", "POST", token, body,
            "resolution=merge-duplicates,return=minimal");
    }


    public static JSONObject loadPreferences(String token, String userId) throws Exception {
        String path = "/rest/v1/user_preferences?select=settings&user_id=eq." + encode(userId) + "&limit=1";
        JSONArray rows = new JSONArray(request(path, "GET", token, null, null));
        if (rows.length() == 0) return new JSONObject();
        JSONObject settings = rows.getJSONObject(0).optJSONObject("settings");
        return settings == null ? new JSONObject() : settings;
    }

    public static JSONArray getInbox(String token, String userId) throws Exception {
        String path = "/rest/v1/smail_messages?select=id,sender_id,subject,body,sent_at,read_at&recipient_id=eq."
            + encode(userId) + "&recipient_deleted_at=is.null&order=sent_at.desc&limit=50";
        return new JSONArray(request(path, "GET", token, null, null));
    }

    public static JSONObject findProfileByUsername(String token, String username) throws Exception {
        String path = "/rest/v1/profiles?select=id,username,smail_address&username=eq." + encode(username) + "&limit=1";
        JSONArray rows = new JSONArray(request(path, "GET", token, null, null));
        if (rows.length() == 0) throw new Exception("No Simple Account was found for that username.");
        return rows.getJSONObject(0);
    }

    public static void sendSmail(String token, String senderId, String recipientId, String subject, String bodyText) throws Exception {
        JSONObject body = new JSONObject();
        body.put("sender_id", senderId);
        body.put("recipient_id", recipientId);
        body.put("subject", subject);
        body.put("body", bodyText);
        request("/rest/v1/smail_messages", "POST", token, body, "return=minimal");
    }

    public static void markSmailRead(String token, String userId, String messageId) throws Exception {
        JSONObject body = new JSONObject();
        body.put("read_at", java.time.Instant.now().toString());
        request("/rest/v1/smail_messages?id=eq." + encode(messageId) + "&recipient_id=eq." + encode(userId),
            "PATCH", token, body, "return=minimal");
    }


    /** Exchange the stored refresh token for a fresh Supabase session. */
    public static JSONObject refreshSession(String refreshToken) throws Exception {
        if (refreshToken == null || refreshToken.trim().isEmpty()) {
            throw new Exception("Your Simple Accounts session needs you to sign in again.");
        }
        JSONObject body = new JSONObject();
        body.put("refresh_token", refreshToken);
        JSONObject session = new JSONObject(request(
            "/auth/v1/token?grant_type=refresh_token", "POST", null, body, null));
        if (session.optString("access_token", "").isEmpty()
                || session.optString("refresh_token", "").isEmpty()) {
            throw new Exception("Simple Accounts could not refresh your session. Please sign in again.");
        }
        return session;
    }

    public static void syncLatestOsRelease(String token) throws Exception {
        String result = request("/functions/v1/sync-simpleos-release", "POST", token, new JSONObject(), null);
        JSONObject response = new JSONObject(result);
        if (!response.optBoolean("published", false)) {
            throw new Exception(response.optString("message", response.optString("error", "No published Simple OS ZIP is available.")));
        }
    }

    public static JSONObject latestOsRelease(String token) throws Exception {
        String path = "/rest/v1/simple_os_releases?select=version,version_code,package_path,sha256,package_size,min_app_version_code,release_notes&published=eq.true&order=version_code.desc&limit=1";
        JSONArray rows = new JSONArray(request(path, "GET", token, null, null));
        return rows.length() == 0 ? null : rows.getJSONObject(0);
    }

    public static void downloadOsPackage(String token, String packagePath, File destination) throws Exception {
        String[] parts = packagePath.split("/");
        StringBuilder safePath = new StringBuilder();
        for (String part : parts) {
            if (part.isEmpty() || part.equals(".") || part.equals("..")) throw new Exception("Invalid package path.");
            if (safePath.length() > 0) safePath.append('/');
            safePath.append(encode(part));
        }
        URL url = new URL(BASE_URL + "/storage/v1/object/authenticated/simple-os-releases/" + safePath);
        HttpURLConnection c = (HttpURLConnection)url.openConnection();
        c.setConnectTimeout(20000); c.setReadTimeout(60000);
        c.setRequestProperty("apikey", API_KEY);
        c.setRequestProperty("Authorization", "Bearer " + token);
        int status = c.getResponseCode();
        if (status != 200) {
            String error = "Storage download failed (HTTP " + status + ").";
            InputStream stream = c.getErrorStream();
            if (stream != null) {
                try (InputStream in = stream) {
                    byte[] b = new byte[4096]; int n; StringBuilder text = new StringBuilder();
                    while ((n = in.read(b)) > 0) text.append(new String(b, 0, n, StandardCharsets.UTF_8));
                    if (text.length() > 0) error += " " + text;
                }
            }
            c.disconnect();
            throw new Exception(error);
        }
        long length = c.getContentLengthLong();
        if (length > 100L * 1024L * 1024L) { c.disconnect(); throw new Exception("OS ZIP is larger than 100 MB."); }
        File parent = destination.getParentFile();
        if (parent != null) parent.mkdirs();
        try (InputStream in = c.getInputStream(); FileOutputStream out = new FileOutputStream(destination)) {
            byte[] buffer = new byte[16384]; int n; long total = 0;
            while ((n = in.read(buffer)) > 0) {
                total += n;
                if (total > 100L * 1024L * 1024L) throw new Exception("OS ZIP exceeded the 100 MB download limit.");
                out.write(buffer, 0, n);
            }
        } finally { c.disconnect(); }
    }
}
