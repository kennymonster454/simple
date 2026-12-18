package com.kenny.simple;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.view.inputmethod.EditorInfo;
import android.view.ViewGroup;
import android.view.View;
import android.widget.*;
import android.content.*;
import android.net.Uri;
import android.webkit.WebView;
import android.webkit.WebSettings;
import android.webkit.WebViewClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceError;
import android.webkit.CookieManager;
import android.webkit.WebStorage;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.os.FileObserver;
import org.json.*;
import java.io.*;
import java.net.*;
import java.text.DateFormat;
import java.util.*;
import java.util.regex.*;

public class MainActivity extends Activity {
    private static final int PICK_HTML = 41;
    private static final int PICK_TEXT = 42;
    private LinearLayout output;
    private EditText command;
    private JSONObject profile;
    private String profileRecoveryNotice = "";
    private File home, profileFile, currentDirectory;
    private boolean offline = false;
    private String vectorIp = "";
    private Dialog webDialog;
    private WebView webView;
    private WebView browserSessionView;
    private boolean browserRestorePending = false;
    private boolean restoringSessionPage = false;
    private int browserRestoreScrollY = 0;
    private final ArrayDeque<String> scriptStack = new ArrayDeque<>();
    private BroadcastReceiver mcpCommandReceiver;
    private FileObserver sprofObserver;
    public static volatile boolean commandReceiverReady = false;


    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(7,27,18));
        getWindow().setNavigationBarColor(Color.rgb(7,27,18));
        File ext=getExternalFilesDir(null);
        home=new File(ext==null?getFilesDir():ext,"Simple");
        if(!home.exists()) home.mkdirs();
        currentDirectory=home;
        profileFile=new File(getFilesDir(),"simple-profile.sprof");
        loadProfile();
        startSprofObserver();
        buildUi();
        if (!profileRecoveryNotice.isEmpty()) {
            line(profileRecoveryNotice);
            Toast.makeText(this, profileRecoveryNotice, Toast.LENGTH_LONG).show();
        }
        line("Simple Android runtime " + profile.optString("profileVersion","1.0") + " loaded.");
        line("Profile source: Simple " + profile.optString("sourceVersion","unknown"));
        line("Type: simple help");
        restoreBrowserSession();

        mcpCommandReceiver = new BroadcastReceiver() {
            @Override public void onReceive(Context context, Intent intent) {
                String requested = intent.getStringExtra(SimpleMcpService.EXTRA_COMMAND);
                if (requested != null && !requested.trim().isEmpty()) {
                    line("[MCP] > " + requested);
                    executeLine(requested);
                }
            }
        };
        IntentFilter mcpFilter = new IntentFilter(SimpleMcpService.ACTION_COMMAND);
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(mcpCommandReceiver, mcpFilter, Context.RECEIVER_NOT_EXPORTED);
        else registerReceiver(mcpCommandReceiver, mcpFilter);
        commandReceiverReady = true;
    }

    @Override protected void onPause() {
        saveBrowserSession();
        if (webView != null) {
            try { CookieManager.getInstance().flush(); } catch (Exception ignored) {}
        }
        super.onPause();
    }

    @Override protected void onDestroy() {
        commandReceiverReady = false;
        if (sprofObserver != null) { sprofObserver.stopWatching(); sprofObserver = null; }
        if (mcpCommandReceiver != null) {
            try { unregisterReceiver(mcpCommandReceiver); } catch (Exception ignored) {}
            mcpCommandReceiver = null;
        }
        super.onDestroy();
    }

    private LinearLayout commandScreen;
    private LinearLayout aiScreen;
    private LinearLayout screenHost;
    private Button simpleTab;
    private Button geminiTab;
    private TextView aiStatus;
    private TextView aiChatLog;
    private EditText aiMessage;
    private final JSONArray aiMessages = new JSONArray();
    private volatile boolean aiRequestRunning = false;

    private void buildUi() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(0);
        root.setBackgroundColor(Color.rgb(7,27,18));

        LinearLayout rail = new LinearLayout(this);
        rail.setOrientation(1);
        rail.setPadding(6,12,6,12);
        rail.setBackgroundColor(Color.rgb(5,20,14));
        root.addView(rail, new LinearLayout.LayoutParams(76,-1));

        simpleTab = new Button(this);
        simpleTab.setText("Simple");
        simpleTab.setTextSize(11);
        rail.addView(simpleTab, new LinearLayout.LayoutParams(-1,52));

        geminiTab = new Button(this);
        geminiTab.setText("Gemini");
        geminiTab.setTextSize(11);
        LinearLayout.LayoutParams geminiTabParams = new LinearLayout.LayoutParams(-1,52);
        geminiTabParams.topMargin = 8;
        rail.addView(geminiTab, geminiTabParams);

        screenHost = new LinearLayout(this);
        screenHost.setOrientation(1);
        root.addView(screenHost, new LinearLayout.LayoutParams(0,-1,1));

        commandScreen = new LinearLayout(this);
        commandScreen.setOrientation(1);
        commandScreen.setPadding(18,18,18,14);
        commandScreen.setBackgroundColor(Color.rgb(7,27,18));

        TextView title = new TextView(this);
        title.setText("SIMPLE");
        title.setTextColor(Color.rgb(134,239,172));
        title.setTextSize(28);
        title.setTypeface(Typeface.DEFAULT,Typeface.BOLD);
        commandScreen.addView(title);

        TextView sub = new TextView(this);
        sub.setText("Simple command center · profile-driven Android runtime");
        sub.setTextColor(Color.LTGRAY);
        sub.setTextSize(12);
        commandScreen.addView(sub);

        ScrollView scroll = new ScrollView(this);
        output = new LinearLayout(this);
        output.setOrientation(1);
        output.setPadding(12,12,12,12);
        output.setBackgroundColor(Color.rgb(16,43,29));
        scroll.addView(output);
        LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(-1,0,1);
        sp.topMargin = 14;
        sp.bottomMargin = 10;
        commandScreen.addView(scroll,sp);

        command = new EditText(this);
        command.setSingleLine(true);
        command.setTextColor(Color.WHITE);
        command.setHintTextColor(Color.GRAY);
        command.setHint("Type a Simple command...");
        command.setImeOptions(EditorInfo.IME_ACTION_SEND);
        commandScreen.addView(command,new LinearLayout.LayoutParams(-1,-2));

        Button run = new Button(this);
        run.setText("RUN COMMAND");
        commandScreen.addView(run);
        run.setOnClickListener(v->runCommand());
        command.setOnEditorActionListener((v,a,e)->{runCommand();return true;});

        aiScreen = new LinearLayout(this);
        aiScreen.setOrientation(1);
        aiScreen.setPadding(20,20,20,20);
        aiScreen.setBackgroundColor(Color.rgb(7,27,18));

        TextView aiTitle = new TextView(this);
        aiTitle.setText("Gemini");
        aiTitle.setTextColor(Color.rgb(134,239,172));
        aiTitle.setTextSize(25);
        aiTitle.setTypeface(Typeface.DEFAULT,Typeface.BOLD);
        aiScreen.addView(aiTitle);

        TextView aiSubtitle = new TextView(this);
        aiSubtitle.setText("AI assistant · AI Cloud tools · Simple MCP");
        aiSubtitle.setTextColor(Color.LTGRAY);
        aiSubtitle.setTextSize(12);
        LinearLayout.LayoutParams subtitleParams = new LinearLayout.LayoutParams(-1,-2);
        subtitleParams.bottomMargin = 18;
        aiScreen.addView(aiSubtitle,subtitleParams);

        aiStatus = new TextView(this);
        aiStatus.setText("Checking AI Cloud...");
        aiStatus.setTextColor(Color.rgb(253,230,138));
        aiStatus.setTextSize(14);
        aiStatus.setTypeface(Typeface.DEFAULT,Typeface.BOLD);
        aiScreen.addView(aiStatus);
        ScrollView aiScroll = new ScrollView(this);
        aiChatLog = new TextView(this);
        aiChatLog.setText("Activate AI Cloud, then chat here.\n");
        aiChatLog.setTextColor(Color.rgb(225,245,230));
        aiChatLog.setTextSize(14);
        aiChatLog.setPadding(12,12,12,12);
        aiChatLog.setBackgroundColor(Color.rgb(16,43,29));
        aiScroll.addView(aiChatLog);
        LinearLayout.LayoutParams aiScrollParams = new LinearLayout.LayoutParams(-1,0,1);
        aiScrollParams.topMargin = 12; aiScrollParams.bottomMargin = 10;
        aiScreen.addView(aiScroll,aiScrollParams);
        aiMessage = new EditText(this);
        aiMessage.setSingleLine(false); aiMessage.setMinLines(1); aiMessage.setMaxLines(4);
        aiMessage.setTextColor(Color.WHITE); aiMessage.setHintTextColor(Color.GRAY);
        aiMessage.setHint("Message AI Cloud...");
        aiScreen.addView(aiMessage,new LinearLayout.LayoutParams(-1,-2));
        Button aiSend = new Button(this);
        aiSend.setText("SEND"); aiScreen.addView(aiSend);
        aiSend.setOnClickListener(v->sendAiMessage());
        aiMessage.setOnEditorActionListener((v,action,event)->{sendAiMessage();return true;});


        screenHost.addView(commandScreen,new LinearLayout.LayoutParams(-1,-1));
        screenHost.addView(aiScreen,new LinearLayout.LayoutParams(-1,-1));
        aiScreen.setVisibility(View.GONE);

        simpleTab.setOnClickListener(v->showMainTab(false));
        geminiTab.setOnClickListener(v->showMainTab(true));
        setContentView(root);
        showMainTab(false);
    }

    private void showMainTab(boolean showAi) {
        if (commandScreen == null || aiScreen == null) return;
        commandScreen.setVisibility(showAi ? View.GONE : View.VISIBLE);
        aiScreen.setVisibility(showAi ? View.VISIBLE : View.GONE);
        simpleTab.setAlpha(showAi ? 0.65f : 1.0f);
        geminiTab.setAlpha(showAi ? 1.0f : 0.65f);
        if (showAi) checkAiCloud();
    }

    private static final String AI_CLOUD_BASE = "http://127.0.0.1:8766";
    private void checkAiCloud() {
        new Thread(() -> {
            HttpURLConnection connection = null;
            try {
                connection = (HttpURLConnection)new URL(AI_CLOUD_BASE + "/status").openConnection();
                connection.setConnectTimeout(1800); connection.setReadTimeout(1800);
                int code = connection.getResponseCode();
                if (code != 200) throw new IOException("HTTP " + code);
                ByteArrayOutputStream bytes = new ByteArrayOutputStream();
                try (InputStream in = connection.getInputStream()) {
                    byte[] buffer = new byte[1024]; int count;
                    while ((count=in.read(buffer))>0) bytes.write(buffer,0,count);
                }
                JSONObject status = new JSONObject(bytes.toString("UTF-8"));
                boolean active = status.optBoolean("active",false);
                String label = active ? "CONNECTED · " + status.optString("provider") + " · " + status.optString("model") + (status.optBoolean("mcpConnected",false) ? " · MCP TOOLS READY" : " · Start simple mcp start") : "AI Cloud found, but no provider is active.";
                runOnUiThread(() -> { aiStatus.setText(label); aiStatus.setTextColor(active ? Color.rgb(134,239,172) : Color.rgb(253,230,138)); });
            } catch (Exception e) {
                runOnUiThread(() -> { aiStatus.setText("AI Cloud offline · Open AI Cloud and activate a provider."); aiStatus.setTextColor(Color.rgb(253,230,138)); });
            } finally { if (connection != null) connection.disconnect(); }
        }, "Simple-AICloud-Status").start();
    }
    private void sendAiMessage() {
        final String prompt = aiMessage.getText().toString().trim();
        if (prompt.isEmpty() || aiRequestRunning) return;
        aiMessage.setText(""); aiRequestRunning = true;
        try { aiMessages.put(new JSONObject().put("role","user").put("content",prompt)); }
        catch (Exception e) { aiRequestRunning=false; return; }
        aiChatLog.append("\nYou: " + prompt + "\nAI: ");
        new Thread(() -> {
            HttpURLConnection connection = null; StringBuilder answer = new StringBuilder();
            try {
                connection = (HttpURLConnection)new URL(AI_CLOUD_BASE + "/v1/chat/completions").openConnection();
                connection.setRequestMethod("POST"); connection.setConnectTimeout(10000); connection.setReadTimeout(120000);
                connection.setDoOutput(true); connection.setRequestProperty("Content-Type","application/json");
                connection.setRequestProperty("Accept","text/event-stream");
                JSONObject body = new JSONObject(); body.put("messages",new JSONArray(aiMessages.toString())); body.put("stream",true);
                byte[] payload=body.toString().getBytes("UTF-8"); connection.setFixedLengthStreamingMode(payload.length);
                try (OutputStream out=connection.getOutputStream()) { out.write(payload); }
                int code=connection.getResponseCode();
                if (code<200 || code>=300) {
                    InputStream err=connection.getErrorStream(); ByteArrayOutputStream bytes=new ByteArrayOutputStream();
                    if(err!=null){byte[] buffer=new byte[1024];int count;while((count=err.read(buffer))>0)bytes.write(buffer,0,count);}
                    throw new IOException("AI Cloud HTTP "+code+": "+bytes.toString("UTF-8"));
                }
                try(BufferedReader reader=new BufferedReader(new InputStreamReader(connection.getInputStream(),"UTF-8"))){
                    String line;
                    while((line=reader.readLine())!=null){
                        if(!line.startsWith("data:"))continue;
                        String data=line.substring(5).trim(); if("[DONE]".equals(data))break;
                        try{
                            JSONObject event=new JSONObject(data); JSONArray choices=event.optJSONArray("choices");
                            if(choices==null||choices.length()==0)continue;
                            JSONObject delta=choices.getJSONObject(0).optJSONObject("delta"); if(delta==null)continue;
                            String token=delta.optString("content","");
                            if(!token.isEmpty()){answer.append(token);runOnUiThread(()->aiChatLog.append(token));}
                        }catch(Exception ignored){}
                    }
                }
                if(answer.length()==0)throw new IOException("AI Cloud returned an empty response.");
                aiMessages.put(new JSONObject().put("role","assistant").put("content",answer.toString()));
                runOnUiThread(()->aiChatLog.append("\n"));
            }catch(Exception e){
                final String message=e.getMessage()==null?"Connection failed":e.getMessage();
                runOnUiThread(()->aiChatLog.append("\n[AI Cloud] "+message+"\n"));
            }finally{
                if(connection!=null)connection.disconnect(); aiRequestRunning=false;
                runOnUiThread(this::checkAiCloud);
            }
        },"Simple-AICloud-Chat").start();
    }

    private void loadProfile() {
        try {
            JSONObject bundled = loadBundledProfile();

            if (!profileFile.exists()) {
                writeText(profileFile, bundled.toString(2));
                profile = bundled;
                return;
            }

            JSONObject installed = null;
            try {
                installed = readStartupProfile(profileFile);
            } catch (Exception activeError) {
                File backupDir = new File(home, "Backups");
                File[] backups = backupDir.listFiles((dir, name) ->
                    name.startsWith("simple-profile-") && name.endsWith(".sprof")
                );
                if (backups != null) {
                    Arrays.sort(backups, (a, b) -> Long.compare(b.lastModified(), a.lastModified()));
                    for (File backup : backups) {
                        try {
                            JSONObject candidate = readStartupProfile(backup);
                            restoreProfileFile(backup);
                            profile = candidate;
                            profileRecoveryNotice = "Profile recovery: restored the latest valid backup.";
                            return;
                        } catch (Exception ignored) {
                            // Try the next newest backup.
                        }
                    }
                }

                restoreProfileFileFromObject(bundled);
                profile = bundled;
                profileRecoveryNotice = "Profile recovery: restored the bundled default profile.";
                return;
            }

            boolean needsMigration = !installed.optString("profileVersion", "")
                .equals(bundled.optString("profileVersion", ""));
            JSONArray defaults = bundled.optJSONArray("commands");
            JSONArray existing = installed.optJSONArray("commands");
            if (defaults != null) for (int i = 0; i < defaults.length(); i++) {
                String id = defaults.getJSONObject(i).optString("id");
                boolean found = false;
                if (existing != null) for (int j = 0; j < existing.length(); j++) {
                    if (id.equals(existing.getJSONObject(j).optString("id"))) { found = true; break; }
                }
                if (!found) needsMigration = true;
            }

            if (needsMigration) {
                JSONObject merged = new JSONObject(bundled.toString());
                JSONObject aliases = new JSONObject();
                JSONObject defaultAliases = bundled.optJSONObject("aliases");
                JSONObject userAliases = installed.optJSONObject("aliases");
                if (defaultAliases != null) {
                    java.util.Iterator<String> it = defaultAliases.keys();
                    while (it.hasNext()) { String k = it.next(); aliases.put(k, defaultAliases.get(k)); }
                }
                if (userAliases != null) {
                    java.util.Iterator<String> it = userAliases.keys();
                    while (it.hasNext()) { String k = it.next(); aliases.put(k, userAliases.get(k)); }
                }
                merged.put("aliases", aliases);

                JSONArray mergedCommands = new JSONArray();
                java.util.HashSet<String> commandIds = new java.util.HashSet<>();
                if (defaults != null) for (int i = 0; i < defaults.length(); i++) {
                    JSONObject item = defaults.getJSONObject(i);
                    mergedCommands.put(item);
                    commandIds.add(item.optString("id"));
                }
                if (existing != null) for (int i = 0; i < existing.length(); i++) {
                    JSONObject item = existing.getJSONObject(i);
                    if (!commandIds.contains(item.optString("id"))) mergedCommands.put(item);
                }
                merged.put("commands", mergedCommands);

                JSONArray mergedFeatures = new JSONArray();
                java.util.HashSet<String> featureIds = new java.util.HashSet<>();
                JSONArray defaultFeatures = bundled.optJSONArray("features");
                JSONArray userFeatures = installed.optJSONArray("features");
                if (defaultFeatures != null) for (int i = 0; i < defaultFeatures.length(); i++) {
                    JSONObject item = defaultFeatures.getJSONObject(i);
                    mergedFeatures.put(item);
                    featureIds.add(item.optString("id"));
                }
                if (userFeatures != null) for (int i = 0; i < userFeatures.length(); i++) {
                    JSONObject item = userFeatures.getJSONObject(i);
                    if (!featureIds.contains(item.optString("id"))) mergedFeatures.put(item);
                }
                merged.put("features", mergedFeatures);

                try {
                    saveProfile(merged);
                    profile = merged;
                } catch (Exception migrationError) {
                    profile = installed;
                    profileRecoveryNotice = "Simple kept your existing profile; automatic profile migration could not be saved.";
                }
            } else {
                profile = installed;
            }
        } catch (Exception e) {
            profile = new JSONObject();
            profileRecoveryNotice = "Simple could not load its bundled profile: " + e.getMessage();
        }
    }

    private JSONObject readStartupProfile(File file) throws Exception {
        JSONObject candidate = readProfile(new String(readBytes(file), "UTF-8"));
        JSONArray commands = candidate.optJSONArray("commands");
        if (commands == null || commands.length() == 0) {
            throw new Exception("Profile has no commands.");
        }
        return candidate;
    }

    private void restoreProfileFile(File source) throws Exception {
        File temp = new File(getFilesDir(), "simple-profile.recovery.tmp");
        copyFile(source, temp);
        readStartupProfile(temp);
        if (profileFile.exists() && !profileFile.delete()) {
            throw new Exception("Could not replace damaged profile.");
        }
        if (!temp.renameTo(profileFile)) {
            copyFile(temp, profileFile);
            temp.delete();
        }
    }

    private void restoreProfileFileFromObject(JSONObject source) throws Exception {
        File temp = new File(getFilesDir(), "simple-profile.recovery.tmp");
        writeText(temp, source.toString(2));
        readStartupProfile(temp);
        if (profileFile.exists() && !profileFile.delete()) {
            throw new Exception("Could not replace damaged profile.");
        }
        if (!temp.renameTo(profileFile)) {
            copyFile(temp, profileFile);
            temp.delete();
        }
    }

    private byte[] readBytes(File f) throws Exception {
        ByteArrayOutputStream b=new ByteArrayOutputStream(); FileInputStream in=new FileInputStream(f);
        byte[] buf=new byte[8192]; int n; while((n=in.read(buf))>0)b.write(buf,0,n); in.close(); return b.toByteArray();
    }
    private JSONObject readProfile(String json) throws Exception {
        JSONObject p=new JSONObject(json);
        if(!"SIMPLE_PROFILE".equals(p.optString("format")) || p.optJSONArray("commands")==null) throw new Exception("Invalid Simple Profile format.");
        return p;
    }
    private void saveProfile(JSONObject p) throws Exception {
        File backupDir=new File(home,"Backups"); backupDir.mkdirs();
        if(profileFile.exists()) copyFile(profileFile,new File(backupDir,"simple-profile-"+System.currentTimeMillis()+".sprof"));
        File temp=new File(getFilesDir(),"simple-profile.tmp");
        writeText(temp,p.toString(2));
        JSONObject verify=readProfile(new String(readBytes(temp),"UTF-8"));
        if(verify.getJSONArray("commands").length()==0) throw new Exception("Profile has no commands.");
        if(!profileFile.delete() && profileFile.exists()) throw new Exception("Could not replace installed profile.");
        if(!temp.renameTo(profileFile)) { copyFile(temp,profileFile); temp.delete(); }
        profile=p;
    }
    private void copyFile(File src,File dst) throws Exception {
        FileInputStream in=new FileInputStream(src); FileOutputStream out=new FileOutputStream(dst);
        byte[] b=new byte[8192]; int n; while((n=in.read(b))>0)out.write(b,0,n); out.close(); in.close();
    }
    private void writeText(File f,String s) throws Exception {
        FileOutputStream o=new FileOutputStream(f); o.write(s.getBytes("UTF-8")); o.flush(); o.close();
    }

    private void line(String s) {
        if(output==null)return;
        TextView t=new TextView(this); t.setText(s); t.setTextColor(Color.rgb(225,245,230)); t.setTextSize(14); t.setPadding(0,4,0,4); output.addView(t);
    }
    private void error(String s) { line("Simple: "+s); }
    private String clean(String s) { return s==null?"":s.trim().replaceFirst("(?i)^simple\\s*","").trim(); }

    private String correctSpelling(String s) {
        try {
            JSONObject aliases=profile.getJSONObject("aliases");
            String[] w=s.split("\\s+",3);
            if(w.length>0 && !w[0].equalsIgnoreCase("say") && aliases.has(w[0].toLowerCase(Locale.ROOT))) w[0]=aliases.getString(w[0].toLowerCase(Locale.ROOT));
            if(w.length>1 && Arrays.asList("show","open","go","create").contains(w[0].toLowerCase(Locale.ROOT)) && aliases.has(w[1].toLowerCase(Locale.ROOT))) w[1]=aliases.getString(w[1].toLowerCase(Locale.ROOT));
            if(w.length>2 && ((w[0].equalsIgnoreCase("show")&&w[1].equalsIgnoreCase("my"))||(w[0].equalsIgnoreCase("create")&&w[1].equalsIgnoreCase("a"))) && aliases.has(w[2].toLowerCase(Locale.ROOT))) w[2]=aliases.getString(w[2].toLowerCase(Locale.ROOT));
            return String.join(" ",w);
        } catch(Exception e) { return s; }
    }

    // SPROF is the live command registry. Watch for profile replacements and
    // also refresh immediately before every command so no stale rules are used.
    private void startSprofObserver() {
        if (sprofObserver != null) sprofObserver.stopWatching();
        sprofObserver = new FileObserver(getFilesDir().getAbsolutePath(),
            FileObserver.CLOSE_WRITE | FileObserver.MOVED_TO | FileObserver.CREATE |
            FileObserver.DELETE | FileObserver.MOVED_FROM) {
            @Override public void onEvent(int event, String path) {
                if (path == null || (!"simple-profile.sprof".equals(path) &&
                    !"simple-profile.tmp".equals(path) && !"simple-profile.recovery.tmp".equals(path))) return;
                if ((event & (FileObserver.DELETE | FileObserver.MOVED_FROM)) != 0) return;
                runOnUiThread(() -> refreshSprofFromDisk(false));
            }
        };
        sprofObserver.startWatching();
    }

    private boolean refreshSprofFromDisk(boolean reportErrors) {
        try {
            if (profileFile == null || !profileFile.isFile()) return false;
            JSONObject latest = readStartupProfile(profileFile);
            profile = latest;
            return true;
        } catch (Exception e) {
            if (reportErrors) error("Could not reload SPROF; keeping the last valid command set. " +
                (e.getMessage() == null ? "" : e.getMessage()));
            return false;
        }
    }

    private void runCommand() {
        String raw=command.getText().toString().trim(); if(raw.isEmpty())return;
        command.setText(""); line("> "+raw); executeLine(raw);
    }
    private void executeLine(String raw) {
        refreshSprofFromDisk(true);
        String s=correctSpelling(clean(raw));
        if(s.isEmpty()) { showHelp(); return; }
        try {
            JSONArray rules=profile.getJSONArray("commands");
            for(int i=0;i<rules.length();i++) {
                JSONObject rule=rules.getJSONObject(i);
                Matcher m=Pattern.compile(rule.getString("pattern"),Pattern.CASE_INSENSITIVE).matcher(s);
                if(m.matches()) { execute(rule.getString("action"),m); return; }
            }
            error("Unknown command: "+s+" (type simple help)");
        } catch(Exception e) { error(e.getMessage()==null?e.toString():e.getMessage()); }
    }

    private File resolvePath(String path) {
        String p=path.trim().replace("\\","/");
        if(p.equals("~")||p.equalsIgnoreCase("simple")||p.equals(".")) return home;
        if(p.matches("(?i)^[a-z]:.*")) { error("Android does not have Windows drive letters. Use the Simple app storage folder."); return null; }
        File f=new File(p); if(!f.isAbsolute()) f=new File(currentDirectory,p);
        return f;
    }
    private void execute(String a,Matcher m) throws Exception {
        switch(a) {
            case "launch-simple-os": startActivity(new Intent(this, SimpleOSActivity.class)); break;
            case "help": showHelp(); break;
            case "mcp": handleMcpCommand(m.group()); break;
            case "version": line("Simple Android "+profile.optString("profileVersion","1.0")+" (PowerShell source "+profile.optString("sourceVersion","unknown")+")"); break;
            case "print": line(m.groupCount()>0?m.group(1):""); break;
            case "time": line(DateFormat.getDateTimeInstance().format(new Date())); break;
            case "clear": output.removeAllViews(); break;
            case "offline": offline=true; line("SIMPLE is now OFFLINE. Local commands still work; updates are disabled."); break;
            case "online": offline=false; line("SIMPLE is now ONLINE."); break;
            case "list-files": listFiles(false,home); break;
            case "list-folders": listFiles(true,home); break;
            case "list-drives": line("Android storage (app-scoped): "+home.getAbsolutePath()); line("Android has no Windows drive letters."); break;
            case "list-files-path": case "list-folders-path": {
                File f=resolvePath(m.group(1)); if(f!=null)listFiles(a.equals("list-folders-path"),f); break;
            }
            case "create-folder": createFolder(m.group(1),m.groupCount()>1?m.group(2):null); break;
            case "find-file": findFile(m.group(1),m.group(2)); break;
            case "open-text": readText(m.group(1)); break;
            case "open-path": openPath(m.group(1)); break;
            case "go-to": {
                File f=resolvePath(m.group(1)); if(f!=null&&f.isDirectory()){currentDirectory=f;line("Current folder: "+f.getAbsolutePath());}else error("Folder not found."); break;
            }
            case "running-programs": line("Simple app process: PID "+android.os.Process.myPid()); line("Android restricts visibility of other apps' processes."); break;
            case "computer-info": line("Android "+Build.VERSION.RELEASE+" (API "+Build.VERSION.SDK_INT+")"); line("Device: "+Build.MANUFACTURER+" "+Build.MODEL); line("App storage: "+home.getAbsolutePath()); break;
            case "wifi": showWifi(); break;
            case "notepad": error("Notepad is a Windows desktop app. Use a text editor installed on Android to edit files."); break;
            case "calculator": {
                Intent i=new Intent(Intent.ACTION_MAIN); i.addCategory(Intent.CATEGORY_APP_CALCULATOR);
                try{startActivity(i);}catch(Exception e){error("No calculator app is installed.");} break;
            }
            case "vector-ip": vectorIp=m.group(1).trim(); getPreferences(0).edit().putString("vector_ip",vectorIp).apply(); line("Vector IP: "+vectorIp); break;
            case "open-window": openWindow(m.group(1)); break;
            case "open-browser": openBrowserTarget(m.group(1)); break;
            case "open-browser-home": showBrowser(null,null,"Simple Browser"); break;
            case "browser-session-setting": setBrowserSession(m.group(1)); break;
            case "browser-session-clear": forgetBrowserTab(); break;
            case "browser-session-status": showBrowserSessionStatus(); break;
            case "create-html": createHtmlPage(m.group(1),m.group(2)); break;
            case "run-file": runFile(m.group(1)); break;
            case "make-game": makeGame(m.group(1),m.group(2)); break;
            case "update": {
                if(offline){error("SIMPLE is OFFLINE. Type simple online before updating.");break;}
                final String port=m.groupCount()>0?m.group(1):null;
                updateProfile(()->{line("Simple profile update complete.");if(port!=null)startLocalWindow(port);});
                break;
            }
            case "update-timeline": if(offline)error("SIMPLE is OFFLINE.");else loadTimeline(); break;
            case "localhost": localhost(m.group(1),m.group(2)); break;
            default: error("This action is not implemented by the Android runtime: "+a);
        }
    }

    private void handleMcpCommand(String matched) {
        String operation = matched.toLowerCase(Locale.ROOT).replaceFirst("^mcp\\s+", "").trim();
        if ("start".equals(operation)) {
            Intent service = new Intent(this, SimpleMcpService.class);
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(service); else startService(service);
            getSharedPreferences("simple_mcp", MODE_PRIVATE).edit().putBoolean("running", true).apply();
            line("Simple MCP starting on http://127.0.0.1:8765/mcp");
            line("Use 'simple mcp status' to view the connection token.");
        } else if ("stop".equals(operation)) {
            stopService(new Intent(this, SimpleMcpService.class));
            getSharedPreferences("simple_mcp", MODE_PRIVATE).edit().putBoolean("running", false).apply();
            line("Simple MCP stopped.");
        } else if ("status".equals(operation)) {
            boolean active = getSharedPreferences("simple_mcp", MODE_PRIVATE).getBoolean("running", false);
            line("Simple MCP: " + (active ? "RUNNING" : "STOPPED"));
            if (active) {
                line("Endpoint: http://127.0.0.1:8765/mcp");
                line("Authorization: Bearer " + getSharedPreferences("simple_mcp", MODE_PRIVATE).getString("token", "not available"));
                line("Transport: authenticated HTTP on loopback only.");
            }
        } else if ("tools".equals(operation)) {
            JSONArray rules = profile.optJSONArray("commands");
            int count = 0;
            if (rules != null) for (int i = 0; i < rules.length(); i++) {
                JSONObject rule = rules.optJSONObject(i);
                JSONArray platforms = rule == null ? null : rule.optJSONArray("platforms");
                if (platforms == null || hasPlatform(platforms, "android")) {
                    if (rule != null) { line("simple_" + rule.optString("id") + " — " + rule.optString("pattern")); count++; }
                }
            }
            JSONArray features = profile.optJSONArray("features");
            int featureCount = 0;
            if (features != null) for (int i = 0; i < features.length(); i++) {
                JSONObject feature = features.optJSONObject(i);
                JSONArray platforms = feature == null ? null : feature.optJSONArray("platforms");
                if (feature != null && (platforms == null || hasPlatform(platforms, "android"))) {
                    line("simple_feature_" + feature.optString("id") + " — " + feature.optString("description"));
                    featureCount++;
                }
            }
            line("MCP exposes " + count + " registered Android Simple commands and " + featureCount + " profile features.");
        } else error("Use simple mcp start, stop, status, or tools.");
    }

    private boolean hasPlatform(JSONArray platforms, String platform) {
        for (int i = 0; i < platforms.length(); i++) if (platform.equalsIgnoreCase(platforms.optString(i))) return true;
        return false;
    }

    private void listFiles(boolean folders,File dir) {
        if(dir==null||!dir.isDirectory()){error("Folder unavailable.");return;}
        File[] fs=dir.listFiles(); if(fs==null||fs.length==0){line("No items found.");return;}
        Arrays.sort(fs,Comparator.comparing(File::getName,String.CASE_INSENSITIVE_ORDER));
        for(File f:fs) if(!folders||f.isDirectory()) line((f.isDirectory()?"[Folder] ":"[File] ")+f.getName());
    }
    private void createFolder(String name,String where) {
        String n=name.trim().replaceAll("^['\"]|['\"]$","");
        if(n.isEmpty()||n.matches(".*[\\\\/:*?\"<>|].*")||n.equals("..")){error("Invalid folder name.");return;}
        File parent=where==null?currentDirectory:resolvePath(where);
        if(parent==null||!parent.isDirectory()){error("Location unavailable.");return;}
        File f=new File(parent,n);
        if(f.exists()){line("Already exists: "+f.getAbsolutePath());return;}
        line(f.mkdirs()?"Created: "+f.getAbsolutePath():"Could not create folder.");
    }
    private void findFile(String name,String where) {
        File root=resolvePath(where); if(root==null||!root.isDirectory()){error("Location unavailable.");return;}
        int count=findRecursive(root,name.trim(),0,100); if(count==0)line("No matching file found.");
    }
    private int findRecursive(File dir,String name,int depth,int max) {
        if(depth>12||max<=0)return 0; File[] fs=dir.listFiles(); if(fs==null)return 0; int found=0;
        for(File f:fs) { if(f.isFile()&&f.getName().equalsIgnoreCase(name)){line(f.getAbsolutePath());found++;if(found>=max)return found;}
            else if(f.isDirectory())found+=findRecursive(f,name,depth+1,max-found);
            if(found>=max)return found;
        } return found;
    }
    private void readText(String path) {
        File f=resolvePath(path); if(f==null||!f.isFile()||!f.getName().toLowerCase(Locale.ROOT).endsWith(".txt")){error("Simple viewer opens existing .txt files in Simple app storage.");return;}
        try{BufferedReader r=new BufferedReader(new InputStreamReader(new FileInputStream(f),"UTF-8"));String x;line("--- "+f.getName()+" ---");boolean any=false;while((x=r.readLine())!=null){line(x);any=true;}if(!any)line("(This file is empty.)");r.close();line("--- End of file ---");}catch(Exception e){error("Could not read text file: "+e.getMessage());}
    }
    private void openPath(String path) {
        File f=resolvePath(path); if(f==null)return;
        if(f.isDirectory()){currentDirectory=f;line("Current folder: "+f.getAbsolutePath());listFiles(false,f);}
        else if(f.isFile()){line("File: "+f.getAbsolutePath());if(f.getName().toLowerCase(Locale.ROOT).endsWith(".txt"))readText(path);else if(f.getName().toLowerCase(Locale.ROOT).matches(".*\\.html?"))openWindow(f.getAbsolutePath());}
        else error("Not found: "+path);
    }
    private void runFile(String path) {
        File f=resolvePath(path.replaceAll("^['\"]|['\"]$",""));
        if(f==null||!f.isFile()){error("File not found: "+path);return;}
        String ext=f.getName().toLowerCase(Locale.ROOT);
        try {
            if(ext.endsWith(".smp")) {
                if(scriptStack.contains(f.getCanonicalPath())){error("SMP script recursion detected.");return;}
                scriptStack.push(f.getCanonicalPath());
                BufferedReader r=new BufferedReader(new InputStreamReader(new FileInputStream(f),"UTF-8"));String x;int count=0;
                while((x=r.readLine())!=null&&count++<500){String t=x.trim();if(!t.isEmpty()&&!t.startsWith("#")){line("> "+t);executeLine(t);}}
                r.close();scriptStack.pop();
            } else if(ext.endsWith(".spe")) runSpe(f);
            else error("Simple runs .smp scripts and .spe games.");
        } catch(Exception e){if(!scriptStack.isEmpty())scriptStack.pop();error("Could not run file: "+e.getMessage());}
    }

    private void runSpe(File f) throws Exception {
        JSONObject game=new JSONObject(new String(readBytes(f),"UTF-8"));
        if(!"SPE".equals(game.optString("format"))||game.optString("html").trim().isEmpty())throw new Exception("Invalid SPE game file.");
        showHtml(game.optString("html"),game.optString("title","SPE Game"),true);
    }
    private void makeGame(String requestedMode,String description) {
        String d=description.trim(), lower=d.toLowerCase(Locale.ROOT), mode="2D";
        if((requestedMode!=null&&requestedMode.equalsIgnoreCase("2.5d"))||lower.matches("(?s).*(2\\.5d|3d-looking|almost fully 3d).*"))mode="2.5D";
        String title="SPE Adventure";
        if(lower.matches("(?s).*(cat|kitten).*"))title="Cat Adventure";
        else if(lower.contains("robot"))title="Robot Adventure";
        else if(lower.matches("(?s).*(space|spaceship|planet|astronaut).*"))title="Space Adventure";
        else if(lower.matches("(?s).*(haunted|ghost).*"))title="Haunted Adventure";
        else if(lower.matches("(?s).*(dinosaur|dino).*"))title="Dinosaur Adventure";
        else if(lower.matches("(?s).*(forest|woods).*"))title="Forest Adventure";
        try {
            String html=gameHtml(title,mode);
            JSONObject game=new JSONObject();game.put("format","SPE");game.put("formatVersion",1);game.put("title",title);game.put("mode",mode);game.put("description",d);game.put("html",html);
            String safe=title.replaceAll("[\\\\/:*?\"<>|]","");
            File target=new File(home,safe+".spe");int n=2;while(target.exists())target=new File(home,safe+"-"+(n++)+".spe");
            writeText(target,game.toString(2));
            line("SPE game created!");line("Title: "+title);line("Mode: "+mode);line("File: "+target.getAbsolutePath());line("Run it with: simple run \""+target.getName()+"\"");
        }catch(Exception e){error("Could not create SPE game: "+e.getMessage());}
    }
    private String gameHtml(String title,String mode) {
        String t=title.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;");
        return "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no'><title>"+t+"</title><style>"+
        "html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101827;color:white;font-family:Arial}canvas{display:block;width:100%;height:100%}#hud{position:fixed;top:10px;left:10px;padding:10px 14px;background:#101827dd;border:1px solid #ffffff55;border-radius:10px}#help{position:fixed;bottom:10px;left:50%;transform:translateX(-50%);padding:8px 12px;background:#101827dd;border-radius:8px;white-space:nowrap}#pad{position:fixed;bottom:52px;left:14px;display:grid;grid-template-columns:48px 48px 48px;grid-template-rows:48px 48px;gap:5px}#pad button{border:1px solid #ffffff66;border-radius:10px;background:#183b2bdd;color:white;font-size:20px;touch-action:none}#win{display:none;position:fixed;inset:0;align-items:center;justify-content:center;background:#07101dcc;font-size:34px;font-weight:bold}</style></head><body><canvas id='game'></canvas><div id='hud'><b>"+t+"</b><div>"+mode+" game</div><div id='score'>Stars: 0/8</div></div><div id='help'>Use arrows / WASD or touch controls · Collect 8 stars</div><div id='pad'><span></span><button data-k='w'>↑</button><span></span><button data-k='a'>←</button><button data-k='s'>↓</button><button data-k='d'>→</button></div><div id='win'>YOU WIN!</div><script>"+
        "const c=document.getElementById('game'),g=c.getContext('2d');let w,h,keys={},score=0,won=false,p={x:100,y:100},stars=[];function size(){w=c.width=innerWidth;h=c.height=innerHeight}addEventListener('resize',size);size();function reset(){score=0;won=false;p.x=w/2;p.y=h/2;stars=[];for(let i=0;i<8;i++)stars.push({x:30+Math.random()*Math.max(1,w-60),y:60+Math.random()*Math.max(1,h-100),got:false})}addEventListener('keydown',e=>{keys[e.key.toLowerCase()]=true;if(e.key.startsWith('Arrow'))e.preventDefault()});addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);document.querySelectorAll('[data-k]').forEach(b=>{let k=b.dataset.k;b.addEventListener('pointerdown',e=>{e.preventDefault();keys[k]=true});['pointerup','pointercancel','pointerleave'].forEach(n=>b.addEventListener(n,()=>keys[k]=false))});function dot(x,y,r,col){g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fillStyle=col;g.fill()}function frame(){g.fillStyle='"+(mode.equals("2.5D")?"#24434d":"#183b2b")+"';g.fillRect(0,0,w,h);g.strokeStyle='#ffffff18';for(let x=0;x<w;x+=50){g.beginPath();g.moveTo(x,0);g.lineTo(x,h);g.stroke()}for(let y=0;y<h;y+=50){g.beginPath();g.moveTo(0,y);g.lineTo(w,y);g.stroke()}if(!won){let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0),m=Math.hypot(dx,dy)||1;p.x=Math.max(12,Math.min(w-12,p.x+dx/m*3));p.y=Math.max(12,Math.min(h-12,p.y+dy/m*3));stars.forEach(s=>{if(!s.got&&Math.hypot(s.x-p.x,s.y-p.y)<20){s.got=true;score++;document.getElementById('score').textContent='Stars: '+score+'/8';if(score===8){won=true;document.getElementById('win').style.display='flex'}}})}stars.forEach(s=>{if(!s.got)dot(s.x,s.y,8,'#ffe58a')});dot(p.x,p.y+4,14,'#0008');dot(p.x,p.y,12,'#54d9e8');dot(p.x,p.y-3,5,'#e5fbff');requestAnimationFrame(frame)}reset();requestAnimationFrame(frame);</script></body></html>";
    }

    private static final String SIMPLE_HOME_HTML = "<!doctype html><html><head><meta name='viewport' content='width=device-width,initial-scale=1'><title>Simple Browser</title><style>body{margin:0;background:#071b12;color:#eaffef;font:16px Arial}header{padding:28px;background:linear-gradient(135deg,#087a3d,#16a34a)}main{padding:22px}code{background:#123b28;padding:3px 6px;border-radius:5px}</style></head><body><header><h1>Simple Browser</h1><p>Your built-in web browser</p></header><main><h2>Welcome</h2><p>Browse websites, open local HTML files, and view localhost pages right inside Simple.</p><p>Try <code>open browser http://127.0.0.1:9000</code> or <code>open browser index.html</code>.</p><p>To make a page, use <code>create html page index.html with &lt;h1&gt;Hello from Simple&lt;/h1&gt;</code>.</p></main></body></html>";

    private void openWindow(String target) { openBrowserTarget(target); }

    private void openBrowserTarget(String target) {
        String p=target.trim().replaceAll("^['\"]|['\"]$","");
        if(p.matches("(?i)^https?://.*")) { showUrl(p,"Simple Browser"); return; }
        File f=resolvePath(p);
        if(f==null||!f.isFile()){error("HTML file not found: "+p);return;}
        String ext=f.getName().toLowerCase(Locale.ROOT);
        if(!ext.endsWith(".html")&&!ext.endsWith(".htm")){error("Please open an .html or .htm file, or enter an http(s) URL.");return;}
        try{showUrl(Uri.fromFile(f).toString(),f.getName());}catch(Exception e){error("Could not open HTML: "+e.getMessage());}
    }

    private void createHtmlPage(String filename,String html) {
        String name=filename.trim().replaceAll("^['\"]|['\"]$","");
        name=name.replaceAll("[\\\\/:*?\"<>|]","");
        if(name.isEmpty()||name.equals(".")||name.equals("..")){error("Choose a valid HTML filename.");return;}
        if(!name.toLowerCase(Locale.ROOT).endsWith(".html")&&!name.toLowerCase(Locale.ROOT).endsWith(".htm"))name+=".html";
        try {
            File target=new File(home,name);
            if(!target.getCanonicalPath().startsWith(home.getCanonicalPath()+File.separator))throw new Exception("Invalid file location.");
            String page=html.trim();
            if(!page.toLowerCase(Locale.ROOT).contains("<html"))page="<!doctype html><html><head><meta name='viewport' content='width=device-width,initial-scale=1'></head><body>"+page+"</body></html>";
            writeText(target,page);
            line("HTML page created: "+target.getAbsolutePath());
            showUrl(Uri.fromFile(target).toString(),name);
        } catch(Exception e){error("Could not create HTML page: "+e.getMessage());}
    }

    private JSONObject findBrowserShortcut(String phrase) {
        if(profile==null||phrase==null)return null;
        String key=phrase.trim();
        if(key.regionMatches(true,0,"simple://",0,9))key=key.substring(9);
        JSONArray shortcuts=profile.optJSONArray("browserShortcuts");
        if(shortcuts==null)return null;
        for(int i=0;i<shortcuts.length();i++){
            JSONObject item=shortcuts.optJSONObject(i);if(item==null)continue;
            String id=item.optString("id",""),trigger=item.optString("trigger","");
            if(key.equalsIgnoreCase(trigger)||key.equalsIgnoreCase(id)||key.equalsIgnoreCase("simple://"+id))return item;
        }
        return null;
    }

    private void loadBrowserShortcut(WebView view,EditText address,JSONObject shortcut) {
        String id=shortcut.optString("id","").replaceAll("[^A-Za-z0-9_-]","");
        if(id.isEmpty())return;
        address.setText("simple://"+id);
        String html=shortcut.optString("html","<!doctype html><html><body><h1>"+shortcut.optString("title","Simple page")+"</h1></body></html>");
        view.loadDataWithBaseURL("https://simple.local/shortcut/"+id+"/",html,"text/html","UTF-8",null);
        saveBrowserSessionUrl("simple://"+id);
    }

    private void showUrl(String url,String title) { showBrowser(url,null,title); }

    private void showBrowser(String url,String html,String title) {
        LinearLayout root=new LinearLayout(this);root.setOrientation(1);root.setBackgroundColor(Color.rgb(7,27,18));
        LinearLayout toolbar=new LinearLayout(this);toolbar.setOrientation(0);toolbar.setPadding(4,5,4,5);toolbar.setGravity(android.view.Gravity.CENTER_VERTICAL);
        Button back=new Button(this);back.setText("‹");toolbar.addView(back,new LinearLayout.LayoutParams(42,48));
        Button forward=new Button(this);forward.setText("›");toolbar.addView(forward,new LinearLayout.LayoutParams(42,48));
        Button reload=new Button(this);reload.setText("↻");toolbar.addView(reload,new LinearLayout.LayoutParams(42,48));
        Button homeButton=new Button(this);homeButton.setText("⌂");toolbar.addView(homeButton,new LinearLayout.LayoutParams(42,48));
        EditText address=new EditText(this);address.setSingleLine(true);address.setTextColor(Color.WHITE);address.setHintTextColor(Color.LTGRAY);address.setHint("Enter website or local file");address.setText(url==null?"simple://home":url);address.setSelectAllOnFocus(true);address.setImeOptions(EditorInfo.IME_ACTION_GO);
        toolbar.addView(address,new LinearLayout.LayoutParams(0,48,1));
        Button go=new Button(this);go.setText("GO");toolbar.addView(go,new LinearLayout.LayoutParams(54,48));
        Button close=new Button(this);close.setText("×");toolbar.addView(close,new LinearLayout.LayoutParams(42,48));
        root.addView(toolbar,new LinearLayout.LayoutParams(-1,-2));
        WebView view=new WebView(this);webView=view;browserSessionView=view;
        WebSettings settings=view.getSettings();settings.setJavaScriptEnabled(true);settings.setDomStorageEnabled(true);settings.setAllowFileAccess(true);settings.setAllowContentAccess(true);settings.setDatabaseEnabled(true);
        CookieManager.getInstance().setAcceptCookie(true);
        view.setWebViewClient(new WebViewClient(){
            @Override public boolean shouldOverrideUrlLoading(WebView v,String next) {
                return !(next.startsWith("http://")||next.startsWith("https://")||next.startsWith("file://")||next.startsWith("content://")||next.startsWith("about:"));
            }
            @Override public void onPageFinished(WebView v,String current) {
                if(current!=null&&!current.equals("about:blank")) {
                    String displayUrl=current.startsWith("https://simple.local/shortcut/")?"simple://"+current.substring("https://simple.local/shortcut/".length()).replace("/",""):current.startsWith("https://simple.local/")?"simple://home":current;
                    address.setText(displayUrl);
                    if(browserRestorePending) {
                        final int savedY=browserRestoreScrollY;
                        v.post(()->v.scrollTo(0,savedY));
                        browserRestorePending=false;
                        restoringSessionPage=false;
                    }
                    saveBrowserSessionUrl(displayUrl);
                }
            }
            @Override public void onReceivedError(WebView v,WebResourceRequest request,WebResourceError error) {
                super.onReceivedError(v,request,error);
                if(request!=null&&request.isForMainFrame()&&restoringSessionPage) {
                    restoringSessionPage=false;
                    browserRestorePending=false;
                    forgetBrowserTab();
                    v.post(()->{
                        address.setText("simple://home");
                        v.loadDataWithBaseURL("https://simple.local/",SIMPLE_HOME_HTML,"text/html","UTF-8",null);
                        line("Saved browser page could not be restored. Simple opened its home page instead.");
                    });
                }
            }
        });
        root.addView(view,new LinearLayout.LayoutParams(-1,0,1));
        webDialog=new Dialog(this);webDialog.setContentView(root);webDialog.show();webDialog.getWindow().setLayout(ViewGroup.LayoutParams.MATCH_PARENT,ViewGroup.LayoutParams.MATCH_PARENT);
        Runnable navigate=()->{
            String entered=address.getText().toString().trim();if(entered.isEmpty())return;
            JSONObject browserShortcut=findBrowserShortcut(entered);
            if(browserShortcut!=null){loadBrowserShortcut(view,address,browserShortcut);return;}
            if(entered.equals("simple://home")){address.setText("simple://home");view.loadDataWithBaseURL("https://simple.local/",SIMPLE_HOME_HTML,"text/html","UTF-8",null);return;}
            if(!entered.matches("(?i)^[a-z][a-z0-9+.-]*://.*")) {
                File local=resolvePath(entered);
                if(local!=null&&local.isFile()&&(local.getName().toLowerCase(Locale.ROOT).endsWith(".html")||local.getName().toLowerCase(Locale.ROOT).endsWith(".htm"))) {
                    try { entered=Uri.fromFile(local).toString(); } catch(Exception ignored) {}
                } else entered="https://"+entered;
            }
            if(entered.startsWith("http://")||entered.startsWith("https://")||entered.startsWith("file://")||entered.startsWith("content://"))view.loadUrl(entered);
            else error("Simple Browser supports web URLs and local HTML files.");
        };
        back.setOnClickListener(v->{if(view.canGoBack())view.goBack();});
        forward.setOnClickListener(v->{if(view.canGoForward())view.goForward();});
        reload.setOnClickListener(v->view.reload());
        homeButton.setOnClickListener(v->{address.setText("simple://home");view.loadDataWithBaseURL("https://simple.local/",SIMPLE_HOME_HTML,"text/html","UTF-8",null);});
        go.setOnClickListener(v->navigate.run());
        address.setOnEditorActionListener((v,a,e)->{navigate.run();return true;});
        close.setOnClickListener(v->webDialog.dismiss());
        webDialog.setOnDismissListener(d->{
            if(browserSessionView==view)saveBrowserSession();
            if(webView==view)webView=null;
            if(browserSessionView==view)browserSessionView=null;
            webDialog=null;
        });
        if(html!=null)view.loadDataWithBaseURL("https://simple.local/",html,"text/html","UTF-8",null);
        else if(url==null)view.loadDataWithBaseURL("https://simple.local/",SIMPLE_HOME_HTML,"text/html","UTF-8",null);
        else {
            if(browserRestorePending) restoringSessionPage=true;
            if(url.equals("simple://home"))view.loadDataWithBaseURL("https://simple.local/",SIMPLE_HOME_HTML,"text/html","UTF-8",null);
            else if(url.startsWith("simple://")){JSONObject shortcut=findBrowserShortcut(url);if(shortcut!=null)loadBrowserShortcut(view,address,shortcut);else view.loadDataWithBaseURL("https://simple.local/",SIMPLE_HOME_HTML,"text/html","UTF-8",null);}
            else view.loadUrl(url);
        }
    }

    private void restoreBrowserSession() {
        android.content.SharedPreferences prefs=getPreferences(0);
        if(!prefs.getBoolean("browser_restore_enabled",true))return;
        String saved=prefs.getString("browser_last_url","");
        if(saved==null||saved.trim().isEmpty())return;
        browserRestoreScrollY=Math.max(0,prefs.getInt("browser_scroll_y",0));
        browserRestorePending=true;
        line("Restoring your last Simple Browser tab...");
        showBrowser(saved,null,"Simple Browser · restored tab");
    }

    private void saveBrowserSessionUrl(String url) {
        if(!getPreferences(0).getBoolean("browser_restore_enabled",true))return;
        if(url==null||url.trim().isEmpty()||url.equals("about:blank"))return;
        getPreferences(0).edit().putString("browser_last_url",url).apply();
    }

    private void saveBrowserSession() {
        if(!getPreferences(0).getBoolean("browser_restore_enabled",true)||browserSessionView==null)return;
        try {
            String current=browserSessionView.getUrl();
            saveBrowserSessionUrl(current);
            getPreferences(0).edit().putInt("browser_scroll_y",Math.max(0,browserSessionView.getScrollY())).apply();
        } catch(Exception ignored) {}
    }

    private void setBrowserSession(String setting) {
        boolean enabled="on".equalsIgnoreCase(setting);
        android.content.SharedPreferences.Editor edit=getPreferences(0).edit().putBoolean("browser_restore_enabled",enabled);
        if(!enabled)edit.remove("browser_last_url").remove("browser_scroll_y");
        edit.apply();
        line(enabled?"Simple will save and restore your last browser tab.":"Browser tab restore is off; the saved tab was forgotten.");
    }

    private void forgetBrowserTab() {
        getPreferences(0).edit().remove("browser_last_url").remove("browser_scroll_y").apply();
        line("Saved browser tab cleared. Website cookies and site storage were kept.");
    }

    private void showBrowserSessionStatus() {
        android.content.SharedPreferences prefs=getPreferences(0);
        line("Browser restore: "+(prefs.getBoolean("browser_restore_enabled",true)?"ON":"OFF"));
        String saved=prefs.getString("browser_last_url","");
        line(saved==null||saved.isEmpty()?"Saved tab: none":"Saved tab: "+saved);
    }

    private void showHtml(String html,String title,boolean game) {
        LinearLayout box=new LinearLayout(this);box.setOrientation(1);
        TextView bar=new TextView(this);bar.setText(title+(game?" · SPE":" · Local window"));bar.setTextColor(Color.WHITE);bar.setBackgroundColor(Color.rgb(7,27,18));bar.setPadding(14,10,14,10);box.addView(bar);
        webView=new WebView(this);WebSettings settings=webView.getSettings();settings.setJavaScriptEnabled(true);settings.setDomStorageEnabled(true);webView.setWebViewClient(new WebViewClient());box.addView(webView,new LinearLayout.LayoutParams(-1,0,1));
        webDialog=new Dialog(this);webDialog.setContentView(box);webDialog.setTitle(title);webDialog.getWindow();webDialog.show();webDialog.getWindow().setLayout(ViewGroup.LayoutParams.MATCH_PARENT,ViewGroup.LayoutParams.MATCH_PARENT);
        if(html!=null)webView.loadDataWithBaseURL("https://simple.local/",html,"text/html","UTF-8",null);
    }
    private void startLocalWindow(String port) {
        String html="<!doctype html><html><meta name='viewport' content='width=device-width,initial-scale=1'><body style='margin:0;background:#071b12;color:#eaffef;font:17px Arial'><header style='padding:30px;background:linear-gradient(135deg,#087a3d,#16a34a)'><h1>SIMPLE</h1>Your local Simple command center</header><main style='padding:24px'><h2>Welcome</h2><p>This local page is displayed inside the Simple Android app. No TCP server or internet is used.</p><p>Local window label: "+port+"</p><h2>Commands</h2><p>simple print · simple show my files · simple make a game where...</p></main></body></html>";
        showBrowser(null,html,"Simple Localhost "+port);
    }
    private void localhost(String action,String port) {
        if(action.equalsIgnoreCase("start")) {
            new AlertDialog.Builder(this).setTitle("Simple Localhost")
                .setMessage("Choose how to open the local window. This matches the Windows profile: it opens a local HTML window, not a network server.")
                .setPositiveButton("Default Simple page",(d,w)->startLocalWindow(port))
                .setNeutralButton("Choose HTML file",(d,w)->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("text/html");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,PICK_HTML);})
                .setNegativeButton("Cancel",null).show();
        } else if(action.equalsIgnoreCase("stop")) {
            if(webDialog!=null&&webDialog.isShowing()){webDialog.dismiss();webDialog=null;webView=null;line("Simple local window closed.");}else line("No Simple local window is open.");
        } else line("Simple localhost is a local HTML window, not a TCP server. Open windows are shown inside this app.");
    }

    private void showWifi() {
        try { WifiManager wm=(WifiManager)getApplicationContext().getSystemService(WIFI_SERVICE);line("Wi-Fi: "+(wm!=null&&wm.isWifiEnabled()?"enabled":"disabled or unavailable"));line("Android may restrict network details without additional permissions."); }
        catch(Exception e){error("Wi-Fi status unavailable on this Android version.");}
    }

    private void updateProfile(Runnable done) {
        line("Checking for Simple profile updates...");
        new Thread(()->{
            try {
                String url="https://raw.githubusercontent.com/kennymonster454/simple/main/app/android/app/src/main/assets/simple-profile.sprof?cacheBust="+System.currentTimeMillis();
                JSONObject latest=readProfile(httpGet(url));
                runOnUiThread(()->{try{
                    String installed=profile.optString("profileVersion","0"), incoming=latest.optString("profileVersion","0");
                    if(installed.equals(incoming)&&latest.toString().equals(profile.toString()))line("Simple profile is already up to date ("+installed+").");
                    else {saveProfile(latest);line("Simple profile updated: "+installed+" → "+incoming);}
                    if(done!=null)done.run();
                }catch(Exception e){error("Could not install profile update: "+e.getMessage());}});
            }catch(Exception e){runOnUiThread(()->error("Update failed. Your installed profile was kept. "+e.getMessage()));}
        }).start();
    }
    private String httpGet(String address) throws Exception {
        HttpURLConnection c=(HttpURLConnection)new URL(address).openConnection();c.setConnectTimeout(12000);c.setReadTimeout(20000);c.setRequestProperty("User-Agent","Simple-Android");c.setRequestProperty("Accept","application/json");c.setRequestProperty("Cache-Control","no-cache, no-store, max-age=0");c.setRequestProperty("Pragma","no-cache");
        int code=c.getResponseCode();InputStream in=code>=200&&code<300?c.getInputStream():c.getErrorStream();if(code<200||code>=300)throw new Exception("HTTP "+code);
        ByteArrayOutputStream b=new ByteArrayOutputStream();byte[] buf=new byte[8192];int n;while((n=in.read(buf))>0)b.write(buf,0,n);in.close();c.disconnect();return new String(b.toByteArray(),"UTF-8");
    }
    private JSONObject loadBundledProfile() throws Exception {
        InputStream in=getAssets().open("simple-profile.sprof");
        ByteArrayOutputStream b=new ByteArrayOutputStream();
        byte[] buf=new byte[8192];int n;while((n=in.read(buf))>0)b.write(buf,0,n);
        in.close();
        return readProfile(new String(b.toByteArray(),"UTF-8"));
    }

    private void loadTimeline() {
        line("Loading original Simple PowerShell history...");
        new Thread(()->{
            try {
                String raw=httpGet("https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100");
                JSONArray commits=new JSONArray(raw);
                ArrayList<String> labels=new ArrayList<>(),shas=new ArrayList<>(),messages=new ArrayList<>(),dates=new ArrayList<>();
                for(int i=0;i<commits.length();i++){
                    JSONObject c=commits.getJSONObject(i);String sha=c.optString("sha");
                    JSONObject cm=c.getJSONObject("commit");String msg=cm.optString("message","").split("\\n")[0];
                    String date=cm.getJSONObject("author").optString("date","");
                    String day=date.length()>=10?date.substring(0,10):"unknown date";
                    shas.add(sha);messages.add(msg);dates.add(date);
                    labels.add((i+1)+". "+day+" · "+sha.substring(0,Math.min(7,sha.length()))+" · "+msg);
                }
                runOnUiThread(()->{
                    if(labels.isEmpty()){error("No original PowerShell profile history found.");return;}
                    String[] choices=labels.toArray(new String[0]);
                    new AlertDialog.Builder(this).setTitle("Simple Historical Timeline").setItems(choices,(d,which)->restoreTimeline(shas.get(which),messages.get(which),dates.get(which))).setNegativeButton("Cancel",null).show();
                });
            }catch(Exception e){runOnUiThread(()->error("Timeline failed: "+e.getMessage()));}
        }).start();
    }

    private void restoreTimeline(String sha,String message,String date) {
        line("Converting selected PowerShell profile into a native Simple Profile...");
        new Thread(()->{
            try {
                String source=httpGet("https://raw.githubusercontent.com/kennymonster454/simple/"+sha+"/Microsoft.PowerShell_profile.ps1");
                JSONObject base=loadBundledProfile();
                JSONObject converted=SimpleProfileConverter.convertPowerShell(source,base,sha,message,date);
                runOnUiThread(()->{
                    try{
                        String v=converted.optString("sourceVersion","unknown");
                        saveProfile(converted);
                        line("Restored converted Simple Profile from PowerShell Simple "+v+".");
                        line("Original commit: "+sha.substring(0,Math.min(7,sha.length()))+" · "+message);
                        line("A backup of the profile you had before restoring was saved.");
                        line("Use simple update to return to the latest Android Simple Profile.");
                    }catch(Exception e){error("Restore failed: "+e.getMessage());}
                });
            }catch(Exception e){runOnUiThread(()->error("Could not convert historical profile: "+e.getMessage()));}
        }).start();
    }

    @Override protected void onActivityResult(int requestCode,int resultCode,Intent data) {
        super.onActivityResult(requestCode,resultCode,data);
        if(resultCode!=RESULT_OK||data==null||data.getData()==null)return;
        Uri uri=data.getData();
        if(requestCode==PICK_HTML) {
            try{getContentResolver().takePersistableUriPermission(uri,Intent.FLAG_GRANT_READ_URI_PERMISSION);}catch(Exception ignored){}
            showUrl(uri.toString(),"Simple Browser · selected HTML");
        } else if(requestCode==PICK_TEXT) {
            try{BufferedReader r=new BufferedReader(new InputStreamReader(getContentResolver().openInputStream(uri),"UTF-8"));String x;while((x=r.readLine())!=null)line(x);r.close();}catch(Exception e){error("Could not read selected text file.");}
        }
    }

    private void showHelp() {
        line("SIMPLE COMMANDS · ANDROID");
        line("simple print <text>  |  simple say <text>  |  simple what time is it");
        line("simple clear screen  |  simple offline  |  simple online");
        line("simple show my files  |  simple show my folders  |  simple show my drives");
        line("simple show files in <folder>  |  simple show folders in <folder>");
        line("simple create a folder called <name> [in <folder>]");
        line("simple find a file called <name> in <folder>");
        line("simple open in simple <file.txt>  |  simple open <folder>");
        line("simple go to <folder>  |  simple run <file.smp or file.spe>");
        line("simple make a game where <description>");
        line("simple make a 2.5d game where <description>");
        line("simple open browser <URL or HTML file>  |  simple create html page <file> with <HTML>");
        line("simple open window <HTML file>  |  simple localhost start/stop/status <port>");
        line("simple vector ip <address>  |  simple open calculator");
        line("simple show my computer info  |  simple show wifi status");
        line("simple update  |  simple update localhost <port>  |  simple update timeline");
        line("simple mcp start  |  simple mcp stop  |  simple mcp status  |  simple mcp tools");
        line("simple show simple version");
        line("simple os (also: simpleoOS) · open the Simple OS desktop");
        line("Files are stored in: "+home.getAbsolutePath());
        line("Android limitations: no Windows drive letters, PowerShell, Notepad, CIM, or full process list.");
    }
}