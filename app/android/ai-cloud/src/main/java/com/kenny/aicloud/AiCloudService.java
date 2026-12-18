package com.kenny.aicloud;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.Service;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.IBinder;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.util.*;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

public class AiCloudService extends Service {
    public static final int PORT=8766;
    private static final String MCP_BASE="http://127.0.0.1:8765";
    private static final String PREFS="ai_cloud_settings", KEY_ALIAS="ai_cloud_api_key_v1";
    private volatile boolean running;
    private ServerSocket server;

    @Override public void onCreate(){
        super.onCreate();
        if(Build.VERSION.SDK_INT>=26){
            NotificationChannel channel=new NotificationChannel("ai_cloud_bridge","AI Cloud bridge",NotificationManager.IMPORTANCE_LOW);
            NotificationManager manager=getSystemService(NotificationManager.class);
            if(manager!=null)manager.createNotificationChannel(channel);
        }
        Notification notification=new Notification.Builder(this,"ai_cloud_bridge")
            .setContentTitle("AI Cloud is active").setContentText("Simple tool bridge ready on port "+PORT)
            .setSmallIcon(android.R.drawable.stat_notify_sync).setOngoing(true).build();
        startForeground(8766,notification);
    }
    @Override public int onStartCommand(Intent intent,int flags,int startId){
        if(!running){running=true;new Thread(this::serve,"AI-Cloud-Bridge").start();}
        return START_STICKY;
    }
    private void serve(){
        try{
            server=new ServerSocket();server.setReuseAddress(true);
            server.bind(new InetSocketAddress(InetAddress.getByName("127.0.0.1"),PORT));
            while(running){Socket client=server.accept();new Thread(()->handle(client),"AI-Cloud-Client").start();}
        }catch(Exception e){running=false;stopSelf();}
    }
    private String readLine(InputStream in)throws IOException{
        ByteArrayOutputStream b=new ByteArrayOutputStream();int c;
        while((c=in.read())!=-1){if(c=='\n')break;if(c!='\r')b.write(c);if(b.size()>8192)throw new IOException("HTTP header too long");}
        return b.toString("UTF-8");
    }
    private void respond(OutputStream out,int code,String label,String body)throws IOException{
        byte[] bytes=body.getBytes(StandardCharsets.UTF_8);
        out.write(("HTTP/1.1 "+code+" "+label+"\r\nContent-Type: application/json; charset=utf-8\r\nContent-Length: "+bytes.length+"\r\nAccess-Control-Allow-Origin: *\r\nAccess-Control-Allow-Headers: Content-Type, Authorization\r\nAccess-Control-Allow-Methods: GET, POST, OPTIONS\r\nConnection: close\r\n\r\n").getBytes(StandardCharsets.US_ASCII));
        out.write(bytes);out.flush();
    }
    private void handle(Socket socket){
        try(Socket client=socket){
            client.setSoTimeout(180000);InputStream in=client.getInputStream();OutputStream out=client.getOutputStream();
            String request=readLine(in);if(request.isEmpty())return;String[] parts=request.split(" ");String method=parts[0],path=parts.length>1?parts[1]:"";int length=0;String h;
            while(!(h=readLine(in)).isEmpty()){int colon=h.indexOf(':');if(colon>0&&h.substring(0,colon).trim().equalsIgnoreCase("Content-Length"))length=Integer.parseInt(h.substring(colon+1).trim());}
            if("OPTIONS".equals(method)){respond(out,200,"OK","{}");return;}\n            SharedPreferences prefs=getSharedPreferences(PREFS,MODE_PRIVATE);
            if("GET".equals(method)&&"/status".equals(path)){
                String mode=prefs.getString("mcp_mode","Simple MCP");
                JSONObject s=new JSONObject();s.put("active",prefs.getBoolean("active",false));s.put("provider",prefs.getString("provider",""));s.put("model",prefs.getString("model",""));s.put("port",PORT);s.put("mode",mode);
                boolean configured="Roblox Open Cloud".equals(mode)
                    ? !prefs.getString("encrypted_roblox_key","").isEmpty() && !prefs.getString("roblox_universe_id","").isEmpty()
                    : false;
                boolean connected=false;
                try{
                    if("Roblox Open Cloud".equals(mode)) connected=configured;
                    else if("Groq.cpl".equals(mode)) connected=discoverGroqCplTools().length()>0;
                    else connected=discoverMcpTools().length()>0;
                }catch(Exception ignored){}
                s.put("mcpConnected",connected);
                s.put("groqCplConnected","Groq.cpl".equals(mode)&&connected);
                respond(out,200,"OK",s.toString());return;
            }
            if(!"POST".equals(method)||!"/v1/chat/completions".equals(path)){respond(out,404,"Not Found","{\"error\":\"Unknown AI Cloud endpoint\"}");return;}
            if(length<1||length>1048576){respond(out,400,"Bad Request","{\"error\":\"Invalid request body\"}");return;}
            byte[] raw=new byte[length];new DataInputStream(in).readFully(raw);JSONObject body=new JSONObject(new String(raw,StandardCharsets.UTF_8));
            if(!prefs.getBoolean("active",false)){respond(out,503,"Service Unavailable","{\"error\":\"Activate AI Cloud first\"}");return;}
            String base=prefs.getString("endpoint","").trim().replaceAll("/+$",""),model=prefs.getString("model","");
            String key=decryptKey(prefs.getString("encrypted_key",""));
            if(base.isEmpty()||model.isEmpty()){respond(out,503,"Service Unavailable","{\"error\":\"Provider configuration incomplete\"}");return;}
            JSONArray messages=body.optJSONArray("messages");if(messages==null)messages=new JSONArray();
            String mode=prefs.getString("mcp_mode","Simple MCP");
            boolean robloxMode="Roblox Open Cloud".equals(mode);
            boolean groqCplMode="Groq.cpl".equals(mode);
            JSONArray tools=new JSONArray();String mcpError="";
            try{
                if(robloxMode) tools=RobloxOpenCloud.tools();
                else if(groqCplMode) tools=discoverGroqCplTools();
                else tools=discoverMcpTools();
            }catch(Exception e){mcpError=e.getMessage()==null?mode+" unavailable":e.getMessage();}
            if(groqCplMode && tools.length()==0){
                respond(out,503,"Service Unavailable",new JSONObject().put("error","Groq.cpl private browser is not connected. Open the updated Groq.cpl app and activate Groq.cpl mode.").toString());return;
            }
            if(robloxMode) {
                messages.put(0,new JSONObject().put("role","system").put("content",
                    "You are AI Cloud in Roblox Open Cloud mode. Use only the supplied read-only Roblox Open Cloud tools to inspect the configured Roblox experience. When asked to build game content, write complete Luau scripts and explain where they belong in Roblox Studio. This Android Open Cloud connection cannot edit Studio's 3D Workspace, insert parts, or run Studio plugins. Never claim you changed the live game or created objects. Do not ask the user to share API keys in chat."));
            } else if(groqCplMode) {
                messages.put(0,new JSONObject().put("role","system").put("content",
                    "You are AI Cloud connected to the Groq.cpl shell. Groq.cpl provides the groqcpl_browse tool, which uses its private in-app WebView to search the public web and read pages. Use that tool when current web information or a webpage is needed. Summarize useful findings and include page titles and URLs. Never claim a page was opened unless the tool returned its contents."));
            }
            body.put("messages",messages);
            JSONArray openAiTools=toOpenAiTools(tools);
            if(openAiTools.length()>0)body.put("tools",openAiTools).put("tool_choice","auto");
            body.put("model",model).put("stream",false);
            String answer="";
            for(int round=0;round<5;round++){
                JSONObject completion=providerRequest(base,key,body);
                JSONObject choice=completion.optJSONArray("choices").optJSONObject(0);
                if(choice==null)throw new IOException("Provider returned no choices.");
                JSONObject assistant=choice.optJSONObject("message");if(assistant==null)throw new IOException("Provider response had no message.");
                JSONArray calls=assistant.optJSONArray("tool_calls");
                if(calls==null||calls.length()==0){answer=assistant.optString("content","");break;}
                messages.put(assistant);
                for(int i=0;i<calls.length();i++){
                    JSONObject call=calls.getJSONObject(i);String callId=call.optString("id","");
                    JSONObject fn=call.optJSONObject("function");if(fn==null)continue;
                    String toolName=fn.optString("name","");JSONObject args;
                    try{args=new JSONObject(fn.optString("arguments","{}"));}catch(Exception bad){args=new JSONObject();}
                    String result;
                    try{
                        result=robloxMode
                            ? callRobloxTool(toolName,args,prefs)
                            : (groqCplMode ? callGroqCplTool(toolName,args) : callMcpTool(toolName,args));
                    }catch(Exception e){result="Tool error: "+(e.getMessage()==null?"MCP call failed":e.getMessage());}
                    messages.put(new JSONObject().put("role","tool").put("tool_call_id",callId).put("content",result));
                }
                body.put("messages",messages);
                if(round==4)throw new IOException("Tool-call limit reached. Ask the AI to finish with the results it has.");
            }
            if(answer.isEmpty())answer=mcpError.isEmpty()?"(No text response)":
                "("+(robloxMode?"Roblox Open Cloud":(groqCplMode?"Groq.cpl private browser":"Simple MCP"))+" is unavailable: "+mcpError+
                (robloxMode?". Check the Roblox API key, Universe ID, and its read scopes.":". Start it in Simple with 'simple mcp start'.")+")";
            writeSse(out,answer);
        }catch(Exception e){try{OutputStream out=socket.getOutputStream();respond(out,502,"Bad Gateway",new JSONObject().put("error",e.getMessage()==null?"AI Cloud request failed":e.getMessage()).toString());}catch(Exception ignored){}}
    }
    private boolean probeGroqCpl(){
        HttpURLConnection c=null;
        try{
            c=(HttpURLConnection)new URL("http://127.0.0.1:10000/health").openConnection();
            c.setConnectTimeout(1200);c.setReadTimeout(1200);c.setRequestMethod("GET");
            return c.getResponseCode()==200;
        }catch(Exception ignored){return false;}
        finally{if(c!=null)c.disconnect();}
    }
    private JSONArray discoverGroqCplTools()throws Exception{
        HttpURLConnection c=(HttpURLConnection)new URL("http://127.0.0.1:10000/tools/list").openConnection();
        c.setConnectTimeout(2500);c.setReadTimeout(4000);c.setRequestMethod("GET");
        try{
            int code=c.getResponseCode();
            if(code<200||code>=300)throw new IOException("Groq.cpl tool list HTTP "+code);
            ByteArrayOutputStream bytes=new ByteArrayOutputStream();
            try(InputStream in=c.getInputStream()){byte[] buf=new byte[2048];int n;while((n=in.read(buf))>0)bytes.write(buf,0,n);}
            JSONArray tools=new JSONObject(bytes.toString("UTF-8")).optJSONArray("tools");
            return tools==null?new JSONArray():tools;
        }finally{c.disconnect();}
    }
    private String callGroqCplTool(String name,JSONObject args)throws Exception{
        JSONObject request=new JSONObject().put("name",name).put("arguments",args);
        byte[] data=request.toString().getBytes(StandardCharsets.UTF_8);
        HttpURLConnection c=(HttpURLConnection)new URL("http://127.0.0.1:10000/tools/call").openConnection();
        c.setRequestMethod("POST");c.setConnectTimeout(4000);c.setReadTimeout(45000);c.setDoOutput(true);
        c.setRequestProperty("Content-Type","application/json");c.setFixedLengthStreamingMode(data.length);
        try(OutputStream out=c.getOutputStream()){out.write(data);}
        int code=c.getResponseCode();InputStream stream=code>=200&&code<300?c.getInputStream():c.getErrorStream();
        ByteArrayOutputStream bytes=new ByteArrayOutputStream();
        if(stream!=null){try(InputStream in=stream){byte[] buf=new byte[2048];int n;while((n=in.read(buf))>0)bytes.write(buf,0,n);}}
        c.disconnect();String raw=bytes.toString("UTF-8");
        if(code<200||code>=300)throw new IOException("Groq.cpl tool HTTP "+code+": "+raw);
        JSONObject response=new JSONObject(raw);if(response.has("error"))throw new IOException(response.optString("error"));
        JSONArray content=response.optJSONArray("content");StringBuilder result=new StringBuilder();
        if(content!=null)for(int i=0;i<content.length();i++){JSONObject item=content.optJSONObject(i);if(item!=null&&"text".equals(item.optString("type")))result.append(item.optString("text")).append("\n");}
        return result.length()==0?response.toString():result.toString().trim();
    }
    private JSONObject providerRequest(String base,String key,JSONObject body)throws Exception{
        String target=base.endsWith("/chat/completions")?base:(base.endsWith("/v1")?base+"/chat/completions":base+"/v1/chat/completions");
        HttpURLConnection c=(HttpURLConnection)new URL(target).openConnection();c.setRequestMethod("POST");c.setConnectTimeout(15000);c.setReadTimeout(120000);c.setDoOutput(true);
        c.setRequestProperty("Content-Type","application/json");if(!key.isEmpty())c.setRequestProperty("Authorization","Bearer "+key);
        try(OutputStream out=c.getOutputStream()){out.write(body.toString().getBytes(StandardCharsets.UTF_8));}
        int code=c.getResponseCode();InputStream stream=code>=200&&code<300?c.getInputStream():c.getErrorStream();ByteArrayOutputStream bytes=new ByteArrayOutputStream();
        if(stream!=null){try(InputStream src=stream){byte[] buf=new byte[4096];int n;while((n=src.read(buf))>0)bytes.write(buf,0,n);}}
        c.disconnect();String response=bytes.toString("UTF-8");if(code<200||code>=300)throw new IOException("Provider HTTP "+code+": "+response);
        return new JSONObject(response);
    }
    private String getMcpToken()throws Exception{
        HttpURLConnection c=(HttpURLConnection)new URL(MCP_BASE+"/mcp/token").openConnection();c.setConnectTimeout(1800);c.setReadTimeout(1800);
        try(InputStream in=c.getInputStream()){ByteArrayOutputStream b=new ByteArrayOutputStream();byte[] buf=new byte[1024];int n;while((n=in.read(buf))>0)b.write(buf,0,n);return new JSONObject(b.toString("UTF-8")).getString("token");}
        finally{c.disconnect();}
    }
    private JSONObject mcpRequest(String token,String method,JSONObject params)throws Exception{
        JSONObject req=new JSONObject().put("jsonrpc","2.0").put("id",System.nanoTime()).put("method",method);if(params!=null)req.put("params",params);
        HttpURLConnection c=(HttpURLConnection)new URL(MCP_BASE+"/mcp").openConnection();c.setRequestMethod("POST");c.setConnectTimeout(3000);c.setReadTimeout(15000);c.setDoOutput(true);
        c.setRequestProperty("Content-Type","application/json");c.setRequestProperty("Authorization","Bearer "+token);
        byte[] data=req.toString().getBytes(StandardCharsets.UTF_8);c.setFixedLengthStreamingMode(data.length);try(OutputStream out=c.getOutputStream()){out.write(data);}
        int code=c.getResponseCode();InputStream stream=code>=200&&code<300?c.getInputStream():c.getErrorStream();ByteArrayOutputStream b=new ByteArrayOutputStream();
        if(stream!=null){try(InputStream src=stream){byte[] buf=new byte[2048];int n;while((n=src.read(buf))>0)b.write(buf,0,n);}}
        c.disconnect();if(code<200||code>=300)throw new IOException("Simple MCP HTTP "+code+": "+b.toString("UTF-8"));
        JSONObject response=new JSONObject(b.toString("UTF-8"));if(response.has("error"))throw new IOException(response.getJSONObject("error").optString("message","MCP error"));
        return response.optJSONObject("result")==null?new JSONObject():response.getJSONObject("result");
    }
    private JSONArray discoverMcpTools()throws Exception{
        String token=getMcpToken();mcpRequest(token,"initialize",new JSONObject().put("protocolVersion","2025-03-26").put("capabilities",new JSONObject()).put("clientInfo",new JSONObject().put("name","AI Cloud").put("version","1.0.2")));
        JSONObject listed=mcpRequest(token,"tools/list",new JSONObject());JSONArray tools=listed.optJSONArray("tools");return tools==null?new JSONArray():tools;
    }
    private JSONArray toOpenAiTools(JSONArray mcpTools)throws Exception{
        JSONArray result=new JSONArray();for(int i=0;i<mcpTools.length();i++){
            JSONObject t=mcpTools.getJSONObject(i);String name=t.optString("name","");if(name.isEmpty())continue;
            JSONObject fn=new JSONObject().put("name",name).put("description",t.optString("description","Simple tool")).put("parameters",t.optJSONObject("inputSchema")==null?new JSONObject().put("type","object").put("properties",new JSONObject()):t.getJSONObject("inputSchema"));
            result.put(new JSONObject().put("type","function").put("function",fn));
        }return result;
    }
    private String callMcpTool(String name,JSONObject args)throws Exception{
        String token=getMcpToken();JSONObject result=mcpRequest(token,"tools/call",new JSONObject().put("name",name).put("arguments",args));
        JSONArray content=result.optJSONArray("content");StringBuilder text=new StringBuilder();
        if(content!=null)for(int i=0;i<content.length();i++){JSONObject item=content.optJSONObject(i);if(item!=null&&"text".equals(item.optString("type")))text.append(item.optString("text")).append("\n");}
        if(result.optBoolean("isError",false))return "Tool returned an error: "+text.toString().trim();
        return text.length()==0?result.toString():text.toString().trim();
    }
    private String callRobloxTool(String name,JSONObject args,SharedPreferences prefs)throws Exception{
        String universe=prefs.getString("roblox_universe_id","");
        String apiKey=decryptKey(prefs.getString("encrypted_roblox_key",""));
        return RobloxOpenCloud.call(name,args,universe,apiKey);
    }
    private void writeSse(OutputStream out,String answer)throws Exception{
        out.write("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream; charset=utf-8\r\nAccess-Control-Allow-Origin: *\r\nAccess-Control-Allow-Headers: Content-Type, Authorization\r\nAccess-Control-Allow-Methods: GET, POST, OPTIONS\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n".getBytes(StandardCharsets.US_ASCII));out.flush();
        // Small text chunks preserve the streaming response contract after any MCP tool round-trips.
        for(int i=0;i<answer.length();i+=24){String part=answer.substring(i,Math.min(answer.length(),i+24));
            JSONObject chunk=new JSONObject().put("choices",new JSONArray().put(new JSONObject().put("delta",new JSONObject().put("content",part))));
            out.write(("data: "+chunk.toString()+"\n\n").getBytes(StandardCharsets.UTF_8));out.flush();}
        out.write("data: [DONE]\n\n".getBytes(StandardCharsets.UTF_8));out.flush();
    }
    private SecretKey getOrCreateKey()throws Exception{
        KeyStore ks=KeyStore.getInstance("AndroidKeyStore");ks.load(null);if(ks.containsAlias(KEY_ALIAS))return(SecretKey)ks.getKey(KEY_ALIAS,null);
        KeyGenerator g=KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES,"AndroidKeyStore");
        g.init(new KeyGenParameterSpec.Builder(KEY_ALIAS,KeyProperties.PURPOSE_ENCRYPT|KeyProperties.PURPOSE_DECRYPT).setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).setRandomizedEncryptionRequired(true).build());return g.generateKey();
    }
    private String decryptKey(String stored)throws Exception{
        if(stored==null||stored.isEmpty())return"";String[] p=stored.split(":",2);Cipher c=Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE,getOrCreateKey(),new GCMParameterSpec(128,Base64.decode(p[0],Base64.NO_WRAP)));
        return new String(c.doFinal(Base64.decode(p[1],Base64.NO_WRAP)),StandardCharsets.UTF_8);
    }
    @Override public void onDestroy(){running=false;try{if(server!=null)server.close();}catch(Exception ignored){}super.onDestroy();}
    @Override public IBinder onBind(Intent intent){return null;}
}
