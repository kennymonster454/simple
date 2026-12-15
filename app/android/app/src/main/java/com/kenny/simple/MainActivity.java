package com.kenny.simple;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import java.io.File;
import java.text.DateFormat;
import java.util.Date;
import java.util.Locale;

public class MainActivity extends Activity {
    private LinearLayout output;
    private EditText command;
    private final File home = new File(android.os.Environment.getExternalStorageDirectory(), "Simple");

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(Color.rgb(7, 27, 18));
        getWindow().setNavigationBarColor(Color.rgb(7, 27, 18));
        home.mkdirs();
        LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setPadding(18, 20, 18, 14); root.setBackgroundColor(Color.rgb(7,27,18));
        TextView title = new TextView(this); title.setText("SIMPLE"); title.setTextColor(Color.rgb(134,239,172)); title.setTextSize(28); title.setTypeface(Typeface.DEFAULT, Typeface.BOLD); root.addView(title);
        TextView subtitle = new TextView(this); subtitle.setText("Simple command center · Android"); subtitle.setTextColor(Color.LTGRAY); subtitle.setTextSize(13); root.addView(subtitle);
        ScrollView scroll = new ScrollView(this); output = new LinearLayout(this); output.setOrientation(LinearLayout.VERTICAL); output.setPadding(12,12,12,12); output.setBackgroundColor(Color.rgb(16,43,29)); scroll.addView(output); LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(-1,0,1); sp.topMargin=16; sp.bottomMargin=12; root.addView(scroll,sp);
        command = new EditText(this); command.setSingleLine(true); command.setTextColor(Color.WHITE); command.setHintTextColor(Color.GRAY); command.setHint("Type a Simple command..."); command.setImeOptions(EditorInfo.IME_ACTION_SEND); root.addView(command,new LinearLayout.LayoutParams(-1,-2));
        Button run = new Button(this); run.setText("RUN COMMAND"); root.addView(run); run.setOnClickListener(v -> runCommand()); command.setOnEditorActionListener((v, action, event) -> { runCommand(); return true; });
        setContentView(root); line("Simple Android 1.0.0 ready."); line("Type: simple help");
    }
    private void line(String s) { TextView t=new TextView(this); t.setText(s); t.setTextColor(Color.rgb(225,245,230)); t.setTextSize(14); t.setPadding(0,4,0,4); output.addView(t); }
    private void runCommand() {
        String raw=command.getText().toString().trim(); if(raw.isEmpty()) return; command.setText(""); line("> "+raw);
        String s=raw.replaceFirst("(?i)^simple\\s*", "").trim(); String low=s.toLowerCase(Locale.ROOT);
        try {
            if(low.equals("help") || low.equals("show commands")) { line("simple print <text>"); line("simple say <text>"); line("simple what time is it"); line("simple show my files"); line("simple show my folders"); line("simple create a folder called <name>"); line("simple clear screen"); line("simple open <file-name>"); line("Files are stored in: "+home.getAbsolutePath()); }
            else if(low.startsWith("print ") || low.startsWith("say ")) line(s.substring(s.indexOf(' ')+1));
            else if(low.equals("what time is it")) line(DateFormat.getDateTimeInstance().format(new Date()));
            else if(low.equals("show my files") || low.equals("show files")) list(false);
            else if(low.equals("show my folders") || low.equals("show folders")) list(true);
            else if(low.startsWith("create a folder called ")) { String n=s.substring("create a folder called ".length()).trim(); if(n.isEmpty() || n.contains("/") || n.contains("..")) line("Invalid folder name."); else { File f=new File(home,n); line(f.mkdirs() ? "Folder created: "+f.getName() : (f.isDirectory()?"Folder already exists.":"Could not create folder.")); } }
            else if(low.equals("clear screen")) output.removeAllViews();
            else if(low.startsWith("open ")) { File f=new File(home,s.substring(5).trim()); line(f.exists()?"Found: "+f.getAbsolutePath():"Not found in Simple folder: "+f.getName()); }
            else if(low.equals("show my drives") || low.equals("show drives")) line("Android storage: "+home.getAbsolutePath());
            else if(low.equals("offline")) line("Simple is ready for offline commands.");
            else if(low.equals("online")) line("Online mode selected. Internet features are not implemented yet.");
            else line("Command not supported on Android yet: "+s);
        } catch(Exception e) { line("Error: "+e.getMessage()); }
    }
    private void list(boolean foldersOnly) { File[] items=home.listFiles(); if(items==null || items.length==0){line("No files yet. Simple storage is empty.");return;} for(File f:items) if(!foldersOnly || f.isDirectory()) line((f.isDirectory()?"[Folder] ":"[File] ")+f.getName()); }
}
