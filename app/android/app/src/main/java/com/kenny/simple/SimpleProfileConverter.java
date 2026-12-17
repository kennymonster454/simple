package com.kenny.simple;

import org.json.JSONArray;
import org.json.JSONObject;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Converts historical Windows PowerShell Simple profiles into the app-readable
 * SIMPLE_PROFILE format. PowerShell source is treated as migration input only;
 * it is never executed by the Android runtime.
 */
public final class SimpleProfileConverter {
    private SimpleProfileConverter() {}

    public static JSONObject convertPowerShell(
            String source,
            JSONObject bundledProfile,
            String commitSha,
            String commitMessage,
            String commitDate) throws Exception {
        if (source == null || source.trim().isEmpty()) {
            throw new Exception("The historical PowerShell profile was empty.");
        }

        JSONObject converted = new JSONObject(bundledProfile.toString());
        Matcher versionMatcher = Pattern.compile("(?m)^\\s*#\\s*VERSION\\s+([^\\r\\n]+)").matcher(source);
        String sourceVersion = versionMatcher.find() ? versionMatcher.group(1).trim() : "unknown";

        JSONArray originalPatterns = new JSONArray();
        JSONArray detectedActions = new JSONArray();
        Matcher patternMatcher = Pattern.compile(
                "(?im)\\$english\\s+-match\\s+(['\"])(.*?)\\1").matcher(source);
        while (patternMatcher.find()) {
            String legacyPattern = patternMatcher.group(2);
            originalPatterns.put(legacyPattern);
            String action = actionForPattern(legacyPattern);
            if (action != null && !contains(detectedActions, action)) detectedActions.put(action);
        }

        // Build the native command list from the Android profile's action
        // implementations. When a historical profile used the English
        // interpreter, only actions represented in its PowerShell rules remain.
        // Very early profiles (before the English interpreter) retain the
        // complete native compatibility catalog rather than becoming unusable.
        String lowerSource = source.toLowerCase(Locale.ROOT);\n        if (lowerSource.contains("simple print")) add(detectedActions, "print");\n        if (lowerSource.contains(".smp") || lowerSource.contains("simple run")) add(detectedActions, "run-file");\n        if (lowerSource.contains(".spe") || lowerSource.contains("make a game")) add(detectedActions, "make-game");\n        if (lowerSource.contains("localhost start")) add(detectedActions, "localhost");\n        if (lowerSource.contains("vector ip")) add(detectedActions, "vector-ip");\n        if (lowerSource.contains("updateurl") || lowerSource.contains("simple update")) add(detectedActions, "update");\n        if (lowerSource.contains("update timeline") || lowerSource.contains("historyurl")) add(detectedActions, "update-timeline");\n        if (lowerSource.contains("simple version") || lowerSource.contains("# version")) add(detectedActions, "version");\n\n        if (detectedActions.length() > 0) {
            JSONArray nativeCommands = converted.getJSONArray("commands");
            JSONArray historicalCommands = new JSONArray();
            for (int i = 0; i < nativeCommands.length(); i++) {
                JSONObject rule = nativeCommands.getJSONObject(i);
                String action = rule.optString("action", "");
                if (contains(detectedActions, action) || isSharedInfrastructure(action)) {
                    historicalCommands.put(new JSONObject(rule.toString()));
                }
            }
            if (historicalCommands.length() > 0) converted.put("commands", historicalCommands);
        }

        String shortSha = commitSha == null ? "unknown" :
                commitSha.substring(0, Math.min(7, commitSha.length()));
        JSONObject provenance = new JSONObject();
        provenance.put("format", "POWERSHELL_PROFILE");
        provenance.put("repository", "kennymonster454/simple");
        provenance.put("path", "Microsoft.PowerShell_profile.ps1");
        provenance.put("commit", commitSha == null ? JSONObject.NULL : commitSha);
        provenance.put("shortCommit", shortSha);
        provenance.put("date", commitDate == null ? "" : commitDate);
        provenance.put("message", commitMessage == null ? "" : commitMessage);
        provenance.put("sourceVersion", sourceVersion);
        provenance.put("convertedAtRuntime", true);
        provenance.put("powerShellPatterns", originalPatterns);
        provenance.put("nativeActions", detectedActions);

        converted.put("sourceVersion", sourceVersion);
        converted.put("profileVersion", "legacy-" + safeVersion(sourceVersion) + "-" + shortSha);
        converted.put("description",
                "Historical Simple profile converted from PowerShell " + sourceVersion +
                ". Android runs the native Simple Profile actions; PowerShell code is retained as migration provenance, not executed.");
        converted.put("legacyPowerShell", provenance);
        converted.put("migrationFormat", "SIMPLE_PROFILE");
        converted.put("migrationFormatVersion", 1);
        return converted;
    }

    private static String safeVersion(String version) {
        return version == null ? "unknown" : version.replaceAll("[^A-Za-z0-9._-]", "_");
    }

    private static void add(JSONArray values, String value) throws Exception {\n        if (!contains(values, value)) values.put(value);\n    }\n\n    private static boolean contains(JSONArray values, String value) {
        for (int i = 0; i < values.length(); i++) {
            if (value.equals(values.optString(i))) return true;
        }
        return false;
    }

    private static boolean isSharedInfrastructure(String action) {
        return "help".equals(action) || "version".equals(action) ||
                "update".equals(action) || "update-timeline".equals(action);
    }

    private static String actionForPattern(String pattern) {
        String p = pattern.toLowerCase(Locale.ROOT);
        if (p.contains("help") || p.contains("show commands")) return "help";
        if (p.contains("show my drives") || p.contains("show drives")) return "list-drives";
        if (p.contains("show files in")) return "list-files-path";
        if (p.contains("show folders in")) return "list-folders-path";
        if (p.contains("show my files") || p.contains("show files")) return "list-files";
        if (p.contains("show my folders") || p.contains("show folders")) return "list-folders";
        if (p.contains("show running programs") || p.contains("show my programs")) return "running-programs";
        if (p.contains("open in simple")) return "open-text";
        if (p.contains("open window")) return "open-window";\n        if (p.contains("open ([a-z]:") || p.contains("open (.+)")) return "open-path";
        if (p.contains("go to")) return "go-to";
        if (p.contains("create a folder")) return "create-folder";
        if (p.contains("find a file")) return "find-file";
        if (p.contains("open notepad")) return "notepad";
        if (p.contains("open calculator")) return "calculator";
        if (p.contains("what time") || p.contains("show the time")) return "time";
        if (p.contains("computer info")) return "computer-info";
        if (p.contains("wifi status")) return "wifi";
        if (p.contains("vector ip")) return "vector-ip";
        if (p.contains("clear screen")) return "clear";
        if (p.contains("offline")) return "offline";
        if (p.contains("online")) return "online";
        if (p.contains("say ") || p.contains("print")) return "print";
        if (p.contains("localhost")) return "localhost";
        if (p.contains("update timeline")) return "update-timeline";
        if (p.contains("update")) return "update";
        if (p.contains("version")) return "version";
        if (p.contains("run ")) return "run-file";
        if (p.contains("game")) return "make-game";
        return null;
    }
}
