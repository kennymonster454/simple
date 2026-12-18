package com.kenny.aicloud;

import android.app.Activity;
import android.os.Bundle;
import android.content.Intent;
import android.os.Build;
import android.graphics.Color;
import android.graphics.Typeface;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.widget.*;
import org.json.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import android.util.Base64;

public class MainActivity extends Activity {
    private static final String PREFS = "ai_cloud_settings";
    private static final String KEY_ALIAS = "ai_cloud_api_key_v1";
    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private android.content.SharedPreferences prefs;
    private Spinner provider, mcpMode;
    private EditText endpoint, model, apiKey, universeId, robloxApiKey, message;
    private TextView activeStatus, chatLog;
    private Button activateButton;
    private boolean active = false;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(12,18,38));
        getWindow().setNavigationBarColor(Color.rgb(12,18,38));
        prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
        buildUi();
        loadSettings();
        if (active) startBridge();
    }

    private int dp(int value) {
        return (int)(value * getResources().getDisplayMetrics().density + 0.5f);
    }

    private TextView text(String value, int size, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(value);
        t.setTextSize(size);
        t.setTextColor(color);
        if (bold) t.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        return t;
    }

    private EditText field(String hint, String value, boolean secret) {
        EditText e = new EditText(this);
        e.setSingleLine(true);
        e.setText(value);
        e.setHint(hint);
        e.setTextColor(Color.WHITE);
        e.setHintTextColor(Color.LTGRAY);
        e.setPadding(dp(12), dp(9), dp(12), dp(9));
        e.setBackgroundColor(Color.rgb(35,43,66));
        if (secret) e.setInputType(129);
        return e;
    }

    private void buildUi() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(1);
        root.setPadding(dp(18), dp(18), dp(18), dp(18));
        root.setBackgroundColor(Color.rgb(12,18,38));

        TextView title = text("AI CLOUD", 27, Color.rgb(147,197,253), true);
        root.addView(title);
        root.addView(text("Connect your own AI provider", 13, Color.LTGRAY, false));

        ScrollView scroll = new ScrollView(this);
        LinearLayout content = new LinearLayout(this);
        content.setOrientation(1);
        content.setPadding(0, dp(16), 0, dp(16));
        scroll.addView(content);
        root.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1));

        content.addView(text("Connection type", 14, Color.WHITE, true));
        provider = new Spinner(this);
        String[] providers = {"Localhost", "Groq", "Custom API"};
        ArrayAdapter<String> adapter = new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, providers);
        provider.setAdapter(adapter);
        content.addView(provider, new LinearLayout.LayoutParams(-1, dp(48)));

        content.addView(text("API endpoint", 13, Color.LTGRAY, false));
        endpoint = field("https://api.groq.com/openai/v1", "", false);
        content.addView(endpoint);
        content.addView(text("Model name", 13, Color.LTGRAY, false));
        model = field("Enter model name", "", false);
        content.addView(model);
        content.addView(text("API key (optional for some localhost servers)", 13, Color.LTGRAY, false));
        apiKey = field("Paste API key", "", true);
        content.addView(apiKey);

        content.addView(text("Tool mode", 14, Color.WHITE, true));
        mcpMode = new Spinner(this);
        String[] modes = {"Simple MCP", "Roblox Open Cloud", "Groq.cpl"};
        ArrayAdapter<String> modeAdapter = new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, modes);
        mcpMode.setAdapter(modeAdapter);
        content.addView(mcpMode, new LinearLayout.LayoutParams(-1, dp(48)));

        content.addView(text("Roblox Universe ID (Roblox mode)", 13, Color.LTGRAY, false));
        universeId = field("Numeric Universe ID", "", false);
        universeId.setInputType(2);
        content.addView(universeId);
        content.addView(text("Roblox Open Cloud API key (stored encrypted on this device)", 13, Color.LTGRAY, false));
        robloxApiKey = field("Paste Roblox API key", "", true);
        content.addView(robloxApiKey);
        content.addView(text("Roblox mode currently provides read-only experience data tools. It does not control Roblox Studio or build 3D objects.", 12, Color.LTGRAY, false));

        activateButton = new Button(this);
        activateButton.setText("ACTIVATE CONNECTION");
        content.addView(activateButton);
        activeStatus = text("Not activated", 14, Color.rgb(253,224,71), true);
        activeStatus.setPadding(0, dp(10), 0, dp(14));
        content.addView(activeStatus);

        content.addView(text("AI CHAT", 18, Color.rgb(147,197,253), true));
        chatLog = text("Activate a provider and choose a model to start chatting.\n", 14, Color.WHITE, false);
        chatLog.setPadding(dp(12), dp(12), dp(12), dp(12));
        chatLog.setBackgroundColor(Color.rgb(25,33,55));
        content.addView(chatLog, new LinearLayout.LayoutParams(-1, dp(180)));

        message = field("Message AI Cloud...", "", false);
        message.setSingleLine(true);
        message.setImeOptions(EditorInfo.IME_ACTION_SEND);
        content.addView(message);
        Button send = new Button(this);
        send.setText("SEND");
        content.addView(send);
        activateButton.setOnClickListener(v -> activate());
        send.setOnClickListener(v -> sendMessage());
        message.setOnEditorActionListener((v, action, event) -> {
            sendMessage();
            return true;
        });
        setContentView(root);
    }

    private void loadSettings() {
        String p = prefs.getString("provider", "Groq");
        String[] values = {"Localhost", "Groq", "Custom API"};
        for (int i=0; i<values.length; i++) if (values[i].equals(p)) provider.setSelection(i);
        endpoint.setText(prefs.getString("endpoint", "https://api.groq.com/openai/v1"));
        model.setText(prefs.getString("model", ""));
        String savedMode = prefs.getString("mcp_mode", "Simple MCP");
        mcpMode.setSelection("Roblox Open Cloud".equals(savedMode) ? 1 : ("Groq.cpl".equals(savedMode) ? 2 : 0));
        universeId.setText(prefs.getString("roblox_universe_id", ""));
        active = prefs.getBoolean("active", false);
        if (active) {
            activeStatus.setText("Saved connection: " + p + " · " + prefs.getString("model", "model"));
            activeStatus.setTextColor(Color.rgb(134,239,172));
        }
    }

    private SecretKey getOrCreateKey() throws Exception {
        KeyStore ks = KeyStore.getInstance("AndroidKeyStore");
        ks.load(null);
        if (ks.containsAlias(KEY_ALIAS)) return (SecretKey) ks.getKey(KEY_ALIAS, null);
        KeyGenerator generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
        generator.init(new KeyGenParameterSpec.Builder(KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setRandomizedEncryptionRequired(true)
            .build());
        return generator.generateKey();
    }

    private String encryptKey(String plain) throws Exception {
        if (plain == null || plain.isEmpty()) return "";
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey());
        byte[] encrypted = cipher.doFinal(plain.getBytes(StandardCharsets.UTF_8));
        return Base64.encodeToString(cipher.getIV(), Base64.NO_WRAP) + ":" +
            Base64.encodeToString(encrypted, Base64.NO_WRAP);
    }

    private String decryptKey() throws Exception {
        String stored = prefs.getString("encrypted_key", "");
        if (stored.isEmpty()) return "";
        String[] parts = stored.split(":", 2);
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateKey(),
            new GCMParameterSpec(128, Base64.decode(parts[0], Base64.NO_WRAP)));
        return new String(cipher.doFinal(Base64.decode(parts[1], Base64.NO_WRAP)), StandardCharsets.UTF_8);
    }

    private boolean probeGroqCpl() {
        HttpURLConnection connection = null;
        try {
            connection = (HttpURLConnection) new URL("http://127.0.0.1:10000/health").openConnection();
            connection.setConnectTimeout(1800);
            connection.setReadTimeout(2500);
            connection.setRequestMethod("GET");
            if (connection.getResponseCode() != 200) return false;
            HttpURLConnection tools = (HttpURLConnection) new URL("http://127.0.0.1:10000/tools/list").openConnection();
            try {
                tools.setConnectTimeout(1800);
                tools.setReadTimeout(2500);
                tools.setRequestMethod("GET");
                if (tools.getResponseCode() != 200) return false;
                String raw = new String(tools.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
                return new JSONObject(raw).optJSONArray("tools") != null
                    && new JSONObject(raw).getJSONArray("tools").length() > 0;
            } finally {
                tools.disconnect();
            }
        } catch (Exception ignored) {
            return false;
        } finally {
            if (connection != null) connection.disconnect();
        }
    }

    private void activate() {
        String selected = provider.getSelectedItem().toString();
        String url = endpoint.getText().toString().trim();
        String chosenModel = model.getText().toString().trim();
        String key = apiKey.getText().toString();
        String selectedMode = mcpMode.getSelectedItem().toString();
        String robloxUniverse = universeId.getText().toString().trim();
        String robloxKey = robloxApiKey.getText().toString().trim();
        if ("Roblox Open Cloud".equals(selectedMode)) {
            if (!robloxUniverse.matches("[0-9]{1,25}")) {
                status("Enter a valid numeric Roblox Universe ID.");
                return;
            }
            if (robloxKey.isEmpty() && prefs.getString("encrypted_roblox_key", "").isEmpty()) {
                status("Add a Roblox Open Cloud API key first.");
                return;
            }
        }
        if (selected.equals("Groq") && url.isEmpty()) url = "https://api.groq.com/openai/v1";
        if (selected.equals("Localhost") && url.isEmpty()) url = "http://127.0.0.1:1234/v1";
        if (selected.equals("Groq") && !url.startsWith("https://")) {
            status("Groq endpoint must use HTTPS.");
            return;
        }
        if (url.isEmpty() || chosenModel.isEmpty()) {
            status("Enter an endpoint and model name first.");
            return;
        }
        final String finalUrl = url;
        if ("Groq.cpl".equals(selectedMode)) {
            activateButton.setEnabled(false);
            status("Checking Groq.cpl private browser…");
            worker.execute(() -> {
                boolean connected = probeGroqCpl();
                runOnUiThread(() -> {
                    activateButton.setEnabled(true);
                    if (!connected) {
                        status("Groq.cpl private browser tool is unavailable. Open the updated Groq.cpl app first.");
                    } else {
                        saveActivation(selected, finalUrl, chosenModel, key, selectedMode, robloxUniverse, robloxKey);
                    }
                });
            });
            return;
        }
        saveActivation(selected, finalUrl, chosenModel, key, selectedMode, robloxUniverse, robloxKey);
    }

    private void saveActivation(String selected, String url, String chosenModel, String key,
                                String selectedMode, String robloxUniverse, String robloxKey) {
        try {
            String encrypted = key.isEmpty() ? prefs.getString("encrypted_key", "") : encryptKey(key);
            String encryptedRoblox = robloxKey.isEmpty()
                ? prefs.getString("encrypted_roblox_key", "") : encryptKey(robloxKey);
            prefs.edit().putString("provider", selected).putString("endpoint", url)
                .putString("model", chosenModel).putString("encrypted_key", encrypted)
                .putString("mcp_mode", selectedMode).putString("roblox_universe_id", robloxUniverse)
                .putString("encrypted_roblox_key", encryptedRoblox)
                .putBoolean("active", true).apply();
            endpoint.setText(url);
            apiKey.setText("");
            robloxApiKey.setText("");
            active = true;
            activeStatus.setText("ACTIVE · " + selected + " · " + chosenModel + " · " + selectedMode);
            activeStatus.setTextColor(Color.rgb(134,239,172));
            append("AI Cloud activated: " + selected + " / " + chosenModel + "\n");
            startBridge();
        } catch (Exception e) {
            status("Could not securely save the API key: " + e.getMessage());
        }
    }

    private void startBridge() {
        try {
            Intent intent = new Intent(this, AiCloudService.class);
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent); else startService(intent);
            append("Local streaming bridge: http://127.0.0.1:8766\n");
        } catch (Exception e) { status("Could not start local bridge: " + e.getMessage()); }
    }

    private void status(String value) {
        activeStatus.setText(value);
        activeStatus.setTextColor(Color.rgb(253,224,71));
    }

    private void append(String value) {
        chatLog.append(value);
    }

    private String chatUrl(String base) {
        String clean = base.replaceAll("/+$", "");
        if (clean.endsWith("/chat/completions")) return clean;
        if (clean.endsWith("/v1")) return clean + "/chat/completions";
        return clean + "/v1/chat/completions";
    }

    private void sendMessage() {
        final String prompt = message.getText().toString().trim();
        if (prompt.isEmpty()) return;
        if (!active || !prefs.getBoolean("active", false)) {
            status("Activate a provider first.");
            return;
        }
        message.setText("");
        append("\nYou: " + prompt + "\nAI Cloud: thinking...\n");
        final String base = prefs.getString("endpoint", "");
        final String chosenModel = prefs.getString("model", "");
        final String selected = prefs.getString("provider", "");
        worker.execute(() -> {
            HttpURLConnection connection = null;
            try {
                String key = decryptKey();
                URL url = new URL(chatUrl(base));
                connection = (HttpURLConnection) url.openConnection();
                connection.setRequestMethod("POST");
                connection.setConnectTimeout(15000);
                connection.setReadTimeout(60000);
                connection.setDoOutput(true);
                connection.setRequestProperty("Content-Type", "application/json");
                if (!key.isEmpty()) connection.setRequestProperty("Authorization", "Bearer " + key);
                JSONObject body = new JSONObject();
                body.put("model", chosenModel);
                JSONArray messages = new JSONArray();
                messages.put(new JSONObject().put("role", "user").put("content", prompt));
                body.put("messages", messages);
                body.put("temperature", 0.7);
                byte[] data = body.toString().getBytes(StandardCharsets.UTF_8);
                try (OutputStream out = connection.getOutputStream()) { out.write(data); }
                int code = connection.getResponseCode();
                InputStream stream = code >= 200 && code < 300 ? connection.getInputStream() : connection.getErrorStream();
                StringBuilder response = new StringBuilder();
                if (stream != null) {
                    try (BufferedReader reader = new BufferedReader(new InputStreamReader(stream, StandardCharsets.UTF_8))) {
                        String line;
                        while ((line = reader.readLine()) != null) response.append(line);
                    }
                }
                if (code < 200 || code >= 300) throw new IOException("HTTP " + code + ": " + response);
                JSONObject json = new JSONObject(response.toString());
                String answer = json.getJSONArray("choices").getJSONObject(0)
                    .getJSONObject("message").optString("content", "(No text response)");
                runOnUiThread(() -> append(answer + "\n"));
            } catch (Exception e) {
                String error = e.getMessage() == null ? "Connection failed" : e.getMessage();
                runOnUiThread(() -> append("Error: " + error + "\n"));
            } finally {
                if (connection != null) connection.disconnect();
            }
        });
    }

    @Override protected void onDestroy() {
        worker.shutdownNow();
        super.onDestroy();
    }
}
