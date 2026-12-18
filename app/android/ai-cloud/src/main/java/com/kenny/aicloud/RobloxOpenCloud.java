package com.kenny.aicloud;

import org.json.JSONArray;
import org.json.JSONObject;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public final class RobloxOpenCloud {
    private static final String BASE = "https://apis.roblox.com/cloud/v2/";
    private RobloxOpenCloud() {}

    public static JSONArray tools() throws Exception {
        JSONArray out = new JSONArray();
        out.put(tool("roblox_list_data_stores",
            "Read the names of data stores in the configured Roblox experience. Read-only.",
            new JSONObject()));
        out.put(tool("roblox_list_data_store_entries",
            "Read entry IDs in a named data store. Requires data_store_id. Read-only.",
            new JSONObject().put("data_store_id", stringField("Data store ID"))));
        out.put(tool("roblox_get_data_store_entry",
            "Read one entry from a named data store. Requires data_store_id and entry_id. Read-only.",
            new JSONObject().put("data_store_id", stringField("Data store ID"))
                .put("entry_id", stringField("Entry ID"))));
        return out;
    }

    private static JSONObject stringField(String description) throws Exception {
        return new JSONObject().put("type", "string").put("description", description);
    }

    private static JSONObject tool(String name, String description, JSONObject properties) throws Exception {
        JSONArray required = new JSONArray();
        java.util.Iterator<String> keys = properties.keys();
        while (keys.hasNext()) required.put(keys.next());
        JSONObject schema = new JSONObject().put("type", "object")
            .put("properties", properties).put("required", required);
        return new JSONObject().put("name", name).put("description", description)
            .put("inputSchema", schema);
    }

    public static String call(String name, JSONObject args, String universeId, String apiKey) throws Exception {
        if (universeId == null || !universeId.matches("[0-9]{1,25}"))
            throw new IllegalArgumentException("Enter a valid numeric Roblox Universe ID in AI Cloud settings.");
        if (apiKey == null || apiKey.trim().isEmpty())
            throw new IllegalStateException("Add a Roblox Open Cloud API key in AI Cloud settings first.");
        String root = "universes/" + universeId + "/data-stores";
        String path;
        if ("roblox_list_data_stores".equals(name)) {
            path = root + "?maxPageSize=50";
        } else {
            String store = encode(args.optString("data_store_id", "").trim());
            if (store.isEmpty()) throw new IllegalArgumentException("data_store_id is required.");
            if ("roblox_list_data_store_entries".equals(name)) {
                path = root + "/" + store + "/entries?scope=global&maxPageSize=50";
            } else if ("roblox_get_data_store_entry".equals(name)) {
                String entry = encode(args.optString("entry_id", "").trim());
                if (entry.isEmpty()) throw new IllegalArgumentException("entry_id is required.");
                path = root + "/" + store + "/entries/" + entry + "?scope=global";
            } else {
                throw new IllegalArgumentException("Unknown Roblox Open Cloud tool: " + name);
            }
        }
        HttpURLConnection connection = (HttpURLConnection) new URL(BASE + path).openConnection();
        connection.setRequestMethod("GET");
        connection.setConnectTimeout(12000);
        connection.setReadTimeout(25000);
        connection.setRequestProperty("x-api-key", apiKey);
        connection.setRequestProperty("Accept", "application/json");
        try {
            int code = connection.getResponseCode();
            InputStream stream = code >= 200 && code < 300
                ? connection.getInputStream() : connection.getErrorStream();
            ByteArrayOutputStream bytes = new ByteArrayOutputStream();
            if (stream != null) {
                try (InputStream input = stream) {
                    byte[] buffer = new byte[4096];
                    int count;
                    while ((count = input.read(buffer)) > 0) bytes.write(buffer, 0, count);
                }
            }
            String response = bytes.toString("UTF-8");
            if (code < 200 || code >= 300)
                throw new java.io.IOException("Roblox Open Cloud HTTP " + code + ": " + response);
            return response.isEmpty() ? "{}" : new JSONObject(response).toString(2);
        } finally {
            connection.disconnect();
        }
    }

    private static String encode(String value) throws Exception {
        return URLEncoder.encode(value, "UTF-8").replace("+", "%20");
    }
}
