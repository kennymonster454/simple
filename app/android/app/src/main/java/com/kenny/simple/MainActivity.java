package com.kenny.simple;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.inputmethod.EditorInfo;
import android.widget.*;
import android.content.*;
import android.net.Uri;
import android.provider.OpenableColumns;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import org.json.*;
import java.io.*;
import java.text.DateFormat;
import java.util.*;
import java.util.regex.*;

public class MainActivity extends Activity {
    private LinearLayout output;
    private EditText command;
    private JSONObject profile;
    private File home;
    private boolean offline = false;
    private String vectorIp = "";
    private String currentPath;
    private final ArrayDeque<String> history = new ArrayDeque<>();
    public MainActivity() { super(); }

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(7,27,18));
        getWindow().setNavigationBarColor(Color.rgb(7,27,18));
        home = new File(getExternalFilesDir(null), "Simple");
        home.mkdirs(); currentPath = home.getAbsolutePath();
        loadProfile();
        LinearLayout root=new LinearLayout(this); root.setOrientation(1); root.setPadding(18,20,18,14); root.setBackgroundColor(Color.rgb(7,27,18));
        TextView title=new TextView(this); title.setText("SIMPLE"); title.setTextColor(Color.rgb(134,239,172)); title.setTextSize(28); title.setTypeface(Typeface.DEFAULT,Typeface.BOLD); root.addView(title);
        TextView sub=new TextView(this); sub.setText("Simple command center · profile-driven Android runtime"); sub.setTextColor(Color.LTGRAY); sub.setTextSize(12); root.addView(sub);
        ScrollView scroll=new ScrollView(this); output=new LinearLayout(this); output.setOrientation(1); output.setPadding(12,12,12,12); output.setBackgroundColor(Color.rgb(16,43,29)); scroll.addView(output);
        LinearLayout.LayoutParams sp=new LinearLayout.LayoutParams(-1,0,1); sp.topMargin=16; sp.bottomMargin=12; root.addView(scroll,sp);
        command=new EditText(this); command.setSingleLine(true); command.setTextColor(Color.WHITE); command.setHintTextColor(Color.GRAY); command.setHint("Type a Simple command..."); command.setImeOptions(EditorInfo.IME_ACTION_SEND); root.addView(command,new LinearLayout.LayoutParams(-1,-2));
        Button run=new Button(this); run.setText("RUN COMMAND"); root.addView(run); run.setOnClickListener(v->runCommand());
        command.setOnEditorActionListener((v,a,e)->{runCommand();return true;});
        setContentView(root);
        line("Simple Android runtime loaded profile " + profile.optString("sourceVersion","unknown") + ".");
        line("Profile format: " + profile.optString("format") + " v" + profile.optInt("formatVersion"));
        line("Type: simple help");
    }
    private void loadProfile() {
        try {
            File f=new File(getFilesDir(),"simple-profile.sprof");
            if(!f.exists()) { InputStream in=getAssets().open("simple-profile.sprof"); FileOutputStream out=new FileOutputStream(f); byte[] b=new byte[8192]; int n; while((n=in.read(b))>0)out.write(b,0,n);out.close();in.close(); }
            byte[] data=new byte[(int)f.length()]; FileInputStream in=new FileInputStream(f); int p=0,n; while((n=in.read(data,p,data.length-p))>0)p+=n;in.close();
            profile=new JSONObject(new String(data,"UTF-8"));
            if(!"SIMPLE_PROFILE".equals(profile.optString("format"))) throw new Exception("Wrong profile format");
        } catch(Exception e) { profile=new JSONObject(); lineSafe("Profile load error: "+e.getMessage()); }
    }
    private void lineSafe(String s) { if(output!=null) line(s); }
    private void line(String s) { TextView t=new TextView(this); t.setText(s); t.setTextColor(Color.rgb(225,245,230)); t.setTextSize(14); t.setPadding(0,4,0,4); output.addView(t); }
    private void runCommand() {
        String raw=command.getText().toString().trim(); if(raw.isEmpty())return; command.setText(""); line("> "+raw);
        String s=raw.replaceFirst("(?i)^simple\\s*","").trim();
        if(s.isEmpty()) { showHelp(); return; }
        if(s.toLowerCase(Locale.ROOT).startsWith("run ")) { runScript(s.substring(4).trim()); return; }
        s=correctSpelling(s);
        try {
            JSONArray rules=profile.getJSONArray("commands");
            for(int i=0;i<rules.length();i++) {
                JSONObject rule=rules.getJSONObject(i); Matcher m=Pattern.compile(rule.getString("pattern"),Pattern.CASE_INSENSITIVE).matcher(s);
                if(m.matches()) { String action=rule.getString("action"); if(!supportsAndroid(rule)) { line("This profile feature is Windows-only: "+rule.optString("id")); return; } execute(action,m); return; }
            }
            line("Unknown Simple command: "+s); line("Type simple help to see commands in this profile.");
        } catch(Exception e) { line("Simple error: "+e.getMessage()); }
    }
    private boolean supportsAndroid(JSONObject rule) { JSONArray a=rule.optJSONArray("platforms"); if(a==null)return false; for(int i=0;i<a.length();i++)if("android".equals(a.optString(i)))return true; return false; }
    private String correctSpelling(String s) {
        try {
            JSONObject aliases=profile.getJSONObject("aliases"); String[] w=s.split("\\s+",3);
            if(w.length>0 && !w[0].equalsIgnoreCase("say") && aliases.has(w[0].toLowerCase(Locale.ROOT))) w[0]=aliases.getString(w[0].toLowerCase(Locale.ROOT));
            if(w.length>1 && Arrays.asList("show","open","go","create").contains(w[0].toLowerCase(Locale.ROOT)) && aliases.has(w[1].toLowerCase(Locale.ROOT))) w[1]=aliases.getString(w[1].toLowerCase(Locale.ROOT));
            return String.join(" ",w);
        } catch(Exception e) { return s; }
    }
    private void execute(String a, Matcher m) throws Exception {
        switch(a) {
            case "help": showHelp(); break;
            case "print": line(m.group(1)); break;
            case "time": line(DateFormat.getDateTimeInstance().format(new Date())); break;
            case "clear": output.removeAllViews(); break;
            case "offline": offline=true; line("SIMPLE is now OFFLINE. Local commands remain available; updates are disabled."); break;
            case "online": offline=false; line("SIMPLE is now ONLINE."); break;
            case "list-files": case "list-folders": listFiles(a.equals("list-folders"),home); break;
            case "list-drives": line("Android app storage: "+home.getAbsolutePath()); line("Android does not use Windows drive letters."); break;
            case "list-files-path": case "list-folders-path": listFiles(a.equals("list-folders-path"),resolvePath(m.group(1))); break;
            case "create-folder": createFolder(m.group(1),m.groupCount()>1?m.group(2):null); break;
            case "find-file": findFile(m.group(1),m.group(2)); break;
            case "open-text": readText(m.group(1)); break;
            case "open-path": openPath(m.group(1)); break;
            case "go-to": File f=resolvePath(m.group(1)); if(f!=null&&f.isDirectory()){currentPath=f.getAbsolutePath();line("Current folder: "+currentPath);}else line("Folder not found."); break;
            case "running-programs": line("Android manages app processes; a complete process list is not available to this app."); break;
            case "computer-info": line("Android "+android.os.Build.VERSION.RELEASE+" (API "+android.os.Build.VERSION.SDK_INT+")"); line("Device: "+android.os.Build.MANUFACTURER+" "+android.os.Build.MODEL); break;
            case "wifi": line("Wi-Fi details are restricted by Android permissions and device policy."); break;
            case "calculator": Intent calc=new Intent(Intent.ACTION_MAIN); calc.addCategory(Intent.CATEGORY_APP_CALCULATOR); try{startActivity(calc);}catch(Exception e){line("No calculator app is available.");} break;
            case "vector-ip": vectorIp=m.group(1); line("Vector IP for this session: "+vectorIp); break;
            case "run-file": runScript(m.group(1)); break;
            case "update": line(offline?"SIMPLE is OFFLINE. Type simple online before updating.":"Profile updater is not configured in this build yet."); break;
            default: line("Feature is declared in the Simple Profile but not yet available in this Android runtime: "+a);
        }
    }
    private File resolvePath(String path) {
        String p=path.trim().replace("\" , "/");
        if(p.equals("~")||p.equalsIgnoreCase("simple"))return home;
        File f=new File(p); if(!f.isAbsolute())f=new File(currentPath,p);
        return f;
    }
    private void listFiles(boolean folders,File dir) {
        if(dir==null||!dir.isDirectory()){line("Folder unavailable: "+(dir==null?"":dir.getAbsolutePath()));return;}
        File[] fs=dir.listFiles(); if(fs==null||fs.length==0){line("No items found.");return;}
        Arrays.sort(fs,Comparator.comparing(File::getName,String.CASE_INSENSITIVE_ORDER));
        for(File f:fs)if(!folders||f.isDirectory())line((f.isDirectory()?"[Folder] ":"[File] ")+f.getName());
    }
    private void createFolder(String name,String where) {
        String n=name.trim().replaceAll("^['\\\"]|['\\\"]$","");
        if(n.isEmpty()||n.contains("/")||n.contains("\\\\")||n.equals("..")){line("Invalid folder name.");return;}
        File parent=where==null?new File(currentPath):resolvePath(where);
        if(parent==null||!parent.isDirectory()){line("Location unavailable.");return;}
        File f=new File(parent,n); if(f.exists()){line("Already exists: "+f.getAbsolutePath());return;}
        line(f.mkdirs()?"Created: "+f.getAbsolutePath():"Could not create folder.");
    }
    private void findFile(String name,String where) {
        File root=resolvePath(where); if(root==null||!root.isDirectory()){line("Location unavailable.");return;}
        findRecursive(root,name.trim(),0);
    }
    private void findRecursive(File d,String name,int depth) {
        if(depth>12)return; File[] fs=d.listFiles(); if(fs==null)return;
        for(File f:fs){if(f.isFile()&&f.getName().equalsIgnoreCase(name))line(f.getAbsolutePath());if(f.isDirectory())findRecursive(f,name,depth+1);}
    }
    private void readText(String path) {
        File f=resolvePath(path); if(f==null||!f.isFile()||!f.getName().toLowerCase(Locale.ROOT).endsWith(".txt")){line("SIMPLE viewer opens existing .txt files only.");return;}
        try{BufferedReader r=new BufferedReader(new InputStreamReader(new FileInputStream(f),"UTF-8"));String x;line("--- "+f.getName()+" ---");while((x=r.readLine())!=null)line(x);r.close();line("--- End of file ---");}catch(Exception e){line("Could not read file: "+e.getMessage());}
    }
    private void openPath(String path) {
        File f=resolvePath(path); if(f!=null&&f.isDirectory()){currentPath=f.getAbsolutePath();line("Current folder: "+currentPath);listFiles(false,f);}else if(f!=null&&f.isFile()){line("File: "+f.getAbsolutePath());}else line("Not found: "+path);
    }
    private void runScript(String path) {
        File f=resolvePath(path.replaceAll("^['\\\"]|['\\\"]$",""));
        if(f==null||!f.isFile()){line("Script file not found: "+path);return;}
        String ext=f.getName().toLowerCase(Locale.ROOT);
        try {
            if(ext.endsWith(".smp")) {
                BufferedReader r=new BufferedReader(new InputStreamReader(new FileInputStream(f),"UTF-8"));String x;int count=0;
                while((x=r.readLine())!=null&&count++<500){String t=x.trim();if(!t.isEmpty()&&!t.startsWith("#")){line("> "+t);command.setText(t);runCommandFromScript(t);}}
                r.close();
            } else if(ext.endsWith(".spe")) { line("SPE files are JSON game packages. Android game playback will be added in a later runtime update."); }
            else line("Simple runs .smp scripts and .spe games.");
        } catch(Exception e){line("Could not run file: "+e.getMessage());}
    }
    private void runCommandFromScript(String s) {
        String prior=command.getText().toString(); command.setText(s); String raw=s; String cleaned=raw.replaceFirst("(?i)^simple\\s*","").trim();
        try { JSONArray rules=profile.getJSONArray("commands"); for(int i=0;i<rules.length();i++){JSONObject rule=rules.getJSONObject(i);Matcher m=Pattern.compile(rule.getString("pattern"),Pattern.CASE_INSENSITIVE).matcher(cleaned);if(m.matches()){if(supportsAndroid(rule))execute(rule.getString("action"),m);else line("Windows-only profile feature: "+rule.optString("id"));command.setText(prior);return;}} line("Unknown command in SMP: "+s); }catch(Exception e){line("SMP error: "+e.getMessage());} command.setText(prior);
    }
    private void showHelp() {
        line("SIMPLE commands (loaded from simple-profile.sprof):");
        line("simple print <text>  |  simple say <text>  |  simple what time is it");
        line("simple show my files  |  simple show my folders  |  simple show my drives");
        line("simple show files in <folder>  |  simple show folders in <folder>");
        line("simple create a folder called <name> [in <folder>]");
        line("simple find a file called <name> in <folder>");
        line("simple open in simple <file.txt>  |  simple open <folder>");
        line("simple go to <folder>  |  simple run <file.smp>");
        line("simple show my computer info  |  simple show wifi status");
        line("simple offline  |  simple online  |  simple update");
        line("Android storage root: "+home.getAbsolutePath());
        line("Windows-only features remain in the Windows PowerShell profile.");
    }
}
