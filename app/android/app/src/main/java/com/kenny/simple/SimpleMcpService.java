package com.kenny.simple;

import android.app.*;
import android.content.*;
import android.os.*;
import org.json.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Locale;

public class SimpleMcpService extends Service {
    public static final String ACTION_COMMAND = "com.kenny.simple.MCP_COMMAND";
    public static final String EXTRA_COMMAND = "simple_command";
    private static final int PORT = 8765;
    private volatile boolean running = false;
    private ServerSocket server;
    private Thread serverThread;
    private String token;
    private JSONObject profile;

    @Override public void onCreate() {
        super.onCreate();
        createChannel();
        token = getSharedPreferences("simple_mcp", MODE_PRIVATE).getString("token", null);
        if (token == null) {
            byte[] bytes = new byte[24]; new SecureRandom().nextBytes(bytes);
            StringBuilder b = new StringBuilder();
            for (byte x : bytes) b.append(String.format(Locale.US, "%02x", x));
            token = b.toString();
            getSharedPreferences("simple_mcp", MODE_PRIVATE).edit().putString("token", token).apply();
        }
        try {
            File f = new File(getFilesDir(), "simple-profile.sprof");
            if (f.isFile()) profile = new JSONObject(readText(f));
            else profile = new JSONObject();
        } catch (Exception e) { profile = new JSONObject(); }
    }

    @Override public int onStartCommand(Intent intent, int flags, int startId) {
        startForeground(8765, buildNotification());
        if (!running) startServer();
        return START_STICKY;
    }

    private void createChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel c = new NotificationChannel("simple_mcp", "Simple MCP", NotificationManager.IMPORTANCE_LOW);
            c.setDescription("User-started local Simple MCP server");
            ((NotificationManager)getSystemService(NOTIFICATION_SERVICE)).createNotificationChannel(c);
        }
    }

    private Notification buildNotification() {
        Intent open = new Intent(this, MainActivity.class);
        PendingIntent pi = PendingIntent.getActivity(this, 8765, open, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        Notification.Builder b = Build.VERSION.SDK_INT >= 26
            ? new Notification.Builder(this, "simple_mcp") : new Notification.Builder(this);
        return b.setSmallIcon(android.R.drawable.stat_notify_sync)
            .setContentTitle("Simple MCP is running")
            .setContentText("Local server · 127.0.0.1:" + PORT)
            .setContentIntent(pi).setOngoing(true).build();
    }

    private void startServer() {
        running = true;
        serverThread = new Thread(() -> {
            try {
                server = new ServerSocket();
                server.setReuseAddress(true);
                server.bind(new InetSocketAddress(InetAddress.getByName("127.0.0.1"), PORT));
                getSharedPreferences("simple_mcp", MODE_PRIVATE).edit().putBoolean("running", true).apply();
                while (running) {
                    Socket socket = server.accept();
                    new Thread(() -> handle(socket), "Simple-MCP-client").start();
                }
            } catch (Exception e) {
                getSharedPreferences("simple_mcp", MODE_PRIVATE).edit().putBoolean("running", false).apply();
                if (running) stopSelf();
            } finally { running = false; }
        }, "Simple-MCP-server");
        serverThread.start();
    }

    private void handle(Socket socket) {
        try {
            socket.setSoTimeout(10000);
            BufferedInputStream in = new BufferedInputStream(socket.getInputStream());
            String request = readLine(in);
            if (request == null) return;
            int contentLength = 0;
            String auth = "";
            String line;
            while ((line = readLine(in)) != null && !line.isEmpty()) {
                int colon = line.indexOf(':');
                if (colon > 0) {
                    String key = line.substring(0, colon).trim().toLowerCase(Locale.ROOT);
                    String value = line.substring(colon + 1).trim();
                    if (key.equals("content-length")) contentLength = Math.min(1024 * 1024, Integer.parseInt(value));
                    if (key.equals("authorization")) auth = value;
                }
            }
            // Local Termux bootstrap: exposes the MCP bearer token only over the loopback-bound server.
            // Keep this endpoint on 127.0.0.1; never bind this service to a LAN interface.
            if (request.startsWith("GET /mcp/token ")) {
                writeHttp(socket, 200, new JSONObject().put("token", token));
                return;
            }
            if (!auth.equals("Bearer " + token)) { writeHttp(socket, 401, new JSONObject().put("error", "Unauthorized")); return; }
            byte[] body = new byte[contentLength];
            int offset = 0;
            while (offset < contentLength) {
                int n = in.read(body, offset, contentLength - offset);
                if (n < 0) break;
                offset += n;
            }
            if (!request.startsWith("POST /mcp ")) { writeHttp(socket, 404, new JSONObject().put("error", "Use POST /mcp")); return; }
            JSONObject input = new JSONObject(new String(body, 0, offset, StandardCharsets.UTF_8));
            JSONObject output = process(input);
            if (input.optString("method").startsWith("notifications/")) {
                writeHttp(socket, 202, new JSONObject());
            } else writeHttp(socket, 200, output);
        } catch (Exception e) {
            try { writeHttp(socket, 400, new JSONObject().put("error", e.getMessage() == null ? "Bad request" : e.getMessage())); }
            catch (Exception ignored) {}
        } finally { try { socket.close(); } catch (Exception ignored) {} }
    }

    private String readLine(InputStream in) throws Exception {
        ByteArrayOutputStream b = new ByteArrayOutputStream();
        int c, prev = -1;
        while ((c = in.read()) != -1) {
            if (prev == 13 && c == 10) break;
            if (prev != -1) b.write(prev);
            prev = c;
        }
        return b.size() == 0 && prev == -1 ? null : b.toString("UTF-8");
    }

    private JSONObject process(JSONObject req) throws Exception {
        try {
            File installed = new File(getFilesDir(), "simple-profile.sprof");
            if (installed.isFile()) profile = new JSONObject(readText(installed));
        } catch (Exception ignored) {}
        Object id = req.opt("id");
        String method = req.optString("method", "");
        JSONObject result = new JSONObject();
        if ("initialize".equals(method)) {
            result.put("protocolVersion", "2025-03-26");
            result.put("capabilities", new JSONObject().put("tools", new JSONObject()));
            result.put("serverInfo", new JSONObject().put("name", "simple-mcp").put("version", "2.1.5"));
        } else if ("ping".equals(method)) {
            result = new JSONObject();
        } else if ("tools/list".equals(method)) {
            result.put("tools", buildTools());
        } else if ("tools/call".equals(method)) {
            JSONObject params = req.optJSONObject("params");
            if (params == null) params = new JSONObject();
            result = callTool(params);
        } else {
            return rpcError(id, -32601, "Method not found: " + method);
        }
        JSONObject response = new JSONObject().put("jsonrpc", "2.0").put("result", result);
        if (id != null && id != JSONObject.NULL) response.put("id", id);
        return response;
    }

    private JSONArray buildTools() throws Exception {
        JSONArray tools = new JSONArray();
        JSONArray commands = profile.optJSONArray("commands");
        if (commands == null) return tools;
        for (int i = 0; i < commands.length(); i++) {
            JSONObject rule = commands.getJSONObject(i);
            JSONArray platforms = rule.optJSONArray("platforms");
            if (platforms != null && !contains(platforms, "android")) continue;
            String id = rule.optString("id", "command-" + i).replaceAll("[^A-Za-z0-9_-]", "_");
            String action = rule.optString("action", "unknown");
            JSONObject input = new JSONObject().put("type", "object")
                .put("properties", new JSONObject().put("command", new JSONObject()
                    .put("type", "string").put("description", "Exact Simple command matching: " + rule.optString("pattern"))))
                .put("required", new JSONArray().put("command"));
            tools.put(new JSONObject().put("name", "simple_" + id)
                .put("description", "Run the registered Simple action '" + action + "' using its profile command.")
                .put("inputSchema", input));
        }
        JSONArray features = profile.optJSONArray("features");
        if (features != null) for (int i = 0; i < features.length(); i++) {
            JSONObject feature = features.getJSONObject(i);
            JSONArray platforms = feature.optJSONArray("platforms");
            if (platforms != null && !contains(platforms, "android")) continue;
            String id = feature.optString("id", "feature-" + i).replaceAll("[^A-Za-z0-9_-]", "_");
            tools.put(new JSONObject().put("name", "simple_feature_" + id)
                .put("description", "Simple profile feature: " + feature.optString("description", id))
                .put("inputSchema", new JSONObject().put("type", "object").put("properties", new JSONObject())));
        }
        return tools;
    }

    private JSONObject callTool(JSONObject params) throws Exception {
        String name = params.optString("name", "");
        JSONObject args = params.optJSONObject("arguments");
        if (args == null) args = new JSONObject();
        if (name.startsWith("simple_feature_")) {
            String featureId = name.substring("simple_feature_".length());
            JSONArray features = profile.optJSONArray("features");
            if (features != null) for (int i = 0; i < features.length(); i++) {
                JSONObject feature = features.getJSONObject(i);
                if (featureId.equals(feature.optString("id"))) {
                    return new JSONObject().put("content", new JSONArray().put(new JSONObject()
                        .put("type", "text").put("text", feature.optString("description", featureId))))
                        .put("isError", false);
                }
            }
            return toolError("Unknown Simple profile feature.");
        }
        String command = args.optString("command", "").trim();
        if (command.isEmpty()) return toolError("Missing command.");
        if (command.length() > 4096) return toolError("Command is too long.");
        String id = name.startsWith("simple_") ? name.substring(7) : "";
        boolean valid = false;
        JSONArray commands = profile.optJSONArray("commands");
        if (commands != null) for (int i = 0; i < commands.length(); i++) {
            JSONObject rule = commands.getJSONObject(i);
            if (rule.optString("id").equals(id)) {
                JSONArray platforms = rule.optJSONArray("platforms");
                if (platforms == null || contains(platforms, "android")) {
                    String normalized = command.replaceFirst("(?i)^simple\\s*", "");
                    valid = java.util.regex.Pattern.compile(rule.optString("pattern"), java.util.regex.Pattern.CASE_INSENSITIVE).matcher(normalized).matches();
                }
                break;
            }
        }
        if (!valid) return toolError("Command does not match this registered Android Simple tool.");
        if (!MainActivity.commandReceiverReady) return toolError("Open Simple once to activate its command runtime, then reconnect to MCP.");
        Intent dispatch = new Intent(ACTION_COMMAND).setPackage(getPackageName()).putExtra(EXTRA_COMMAND, command);
        sendBroadcast(dispatch);
        return new JSONObject().put("content", new JSONArray().put(new JSONObject()
            .put("type", "text").put("text", "Command accepted by Simple. The app will execute it if its command runtime is active.")))
            .put("isError", false);
    }

    private JSONObject toolError(String message) throws Exception {
        return new JSONObject().put("content", new JSONArray().put(new JSONObject().put("type", "text").put("text", message))).put("isError", true);
    }
    private JSONObject rpcError(Object id, int code, String message) throws Exception {
        JSONObject err = new JSONObject().put("code", code).put("message", message);
        JSONObject out = new JSONObject().put("jsonrpc", "2.0").put("error", err);
        if (id != null && id != JSONObject.NULL) out.put("id", id);
        return out;
    }
    private boolean contains(JSONArray a, String value) {
        for (int i = 0; i < a.length(); i++) if (value.equalsIgnoreCase(a.optString(i))) return true;
        return false;
    }
    private void writeHttp(Socket socket, int status, JSONObject data) throws Exception {
        byte[] bytes = data.toString().getBytes(StandardCharsets.UTF_8);
        OutputStream out = socket.getOutputStream();
        String statusText = status == 200 ? "OK" : status == 202 ? "Accepted" : status == 401 ? "Unauthorized" : status == 404 ? "Not Found" : "Bad Request";
        String headers = "HTTP/1.1 " + status + " " + statusText + "\r\nContent-Type: application/json\r\nContent-Length: " + bytes.length + "\r\nConnection: close\r\n\r\n";
        out.write(headers.getBytes(StandardCharsets.US_ASCII)); out.write(bytes); out.flush();
    }

    public static boolean isRunning(Context context) {
        return context.getSharedPreferences("simple_mcp", MODE_PRIVATE).getBoolean("running", false);
    }
    @Override public void onDestroy() {
        running = false;
        try { if (server != null) server.close(); } catch (Exception ignored) {}
        getSharedPreferences("simple_mcp", MODE_PRIVATE).edit().putBoolean("running", false).apply();
        stopForeground(true);
        super.onDestroy();
    }
    @Override public android.os.IBinder onBind(Intent intent) { return null; }
    private String readText(File f) throws Exception {
        ByteArrayOutputStream b = new ByteArrayOutputStream();
        FileInputStream in = new FileInputStream(f); byte[] buf = new byte[4096]; int n;
        while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
        in.close(); return b.toString("UTF-8");
    }
}
