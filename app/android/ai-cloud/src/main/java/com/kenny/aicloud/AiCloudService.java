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
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

public class AiCloudService extends Service {
    public static final int PORT=8765;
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
            .setContentTitle("AI Cloud is active").setContentText("Streaming bridge ready for Simple on port "+PORT)
            .setSmallIcon(android.R.drawable.stat_notify_sync).setOngoing(true).build();
        startForeground(8765,notification);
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
        out.write(("HTTP/1.1 "+code+" "+label+"\r\nContent-Type: application/json; charset=utf-8\r\nContent-Length: "+bytes.length+"\r\nConnection: close\r\n\r\n").getBytes(StandardCharsets.US_ASCII));
        out.write(bytes);out.flush();
    }
    private void handle(Socket socket){
        try(Socket client=socket){
            client.setSoTimeout(120000);InputStream in=client.getInputStream();OutputStream out=client.getOutputStream();
            String request=readLine(in);if(request.isEmpty())return;String[] parts=request.split(" ");
            String method=parts[0],path=parts.length>1?parts[1]:"";int length=0;String h;
            while(!(h=readLine(in)).isEmpty()){int colon=h.indexOf(':');if(colon>0&&h.substring(0,colon).trim().equalsIgnoreCase("Content-Length"))length=Integer.parseInt(h.substring(colon+1).trim());}
            SharedPreferences prefs=getSharedPreferences(PREFS,MODE_PRIVATE);
            if("GET".equals(method)&&"/status".equals(path)){
                JSONObject s=new JSONObject();s.put("active",prefs.getBoolean("active",false));s.put("provider",prefs.getString("provider",""));s.put("model",prefs.getString("model",""));s.put("port",PORT);
                respond(out,200,"OK",s.toString());return;
            }
            if(!"POST".equals(method)||!"/v1/chat/completions".equals(path)){respond(out,404,"Not Found","{\"error\":\"Unknown AI Cloud endpoint\"}");return;}
            if(length<1||length>1048576){respond(out,400,"Bad Request","{\"error\":\"Invalid request body\"}");return;}
            byte[] raw=new byte[length];new DataInputStream(in).readFully(raw);JSONObject body=new JSONObject(new String(raw,StandardCharsets.UTF_8));
            if(!prefs.getBoolean("active",false)){respond(out,503,"Service Unavailable","{\"error\":\"Activate AI Cloud first\"}");return;}
            String base=prefs.getString("endpoint","").trim().replaceAll("/+$",""),model=prefs.getString("model","");
            String key=decryptKey(prefs.getString("encrypted_key",""));
            if(base.isEmpty()||model.isEmpty()){respond(out,503,"Service Unavailable","{\"error\":\"Provider configuration incomplete\"}");return;}
            String target=base.endsWith("/chat/completions")?base:(base.endsWith("/v1")?base+"/chat/completions":base+"/v1/chat/completions");
            body.put("model",model);body.put("stream",true);
            HttpURLConnection upstream=(HttpURLConnection)new URL(target).openConnection();
            upstream.setRequestMethod("POST");upstream.setConnectTimeout(15000);upstream.setReadTimeout(120000);upstream.setDoOutput(true);
            upstream.setRequestProperty("Content-Type","application/json");upstream.setRequestProperty("Accept","text/event-stream");
            if(!key.isEmpty())upstream.setRequestProperty("Authorization","Bearer "+key);
            try(OutputStream o=upstream.getOutputStream()){o.write(body.toString().getBytes(StandardCharsets.UTF_8));}
            int code=upstream.getResponseCode();
            if(code<200||code>=300){
                InputStream err=upstream.getErrorStream();ByteArrayOutputStream b=new ByteArrayOutputStream();
                if(err!=null){byte[] buf=new byte[1024];int n;while((n=err.read(buf))>0)b.write(buf,0,n);}
                respond(out,502,"Bad Gateway",new JSONObject().put("error","Provider HTTP "+code+": "+b.toString("UTF-8")).toString());upstream.disconnect();return;
            }
            out.write("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream; charset=utf-8\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n".getBytes(StandardCharsets.US_ASCII));out.flush();
            try(BufferedReader reader=new BufferedReader(new InputStreamReader(upstream.getInputStream(),StandardCharsets.UTF_8))){
                String line;while((line=reader.readLine())!=null){
                    if(!line.startsWith("data:"))continue;String data=line.substring(5).trim();if("[DONE]".equals(data))break;
                    try{
                        JSONObject event=new JSONObject(data);JSONArray choices=event.optJSONArray("choices");if(choices==null||choices.length()==0)continue;
                        JSONObject delta=choices.getJSONObject(0).optJSONObject("delta");if(delta==null)continue;
                        String token=delta.optString("content","");if(token.isEmpty())continue;
                        JSONObject chunk=new JSONObject().put("choices",new JSONArray().put(new JSONObject().put("delta",new JSONObject().put("content",token))));
                        out.write(("data: "+chunk.toString()+"\n\n").getBytes(StandardCharsets.UTF_8));out.flush();
                    }catch(Exception ignored){}
                }
            }
            out.write("data: [DONE]\n\n".getBytes(StandardCharsets.UTF_8));out.flush();upstream.disconnect();
        }catch(Exception ignored){}
    }
    private SecretKey getOrCreateKey()throws Exception{
        KeyStore ks=KeyStore.getInstance("AndroidKeyStore");ks.load(null);
        if(ks.containsAlias(KEY_ALIAS))return(SecretKey)ks.getKey(KEY_ALIAS,null);
        KeyGenerator g=KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES,"AndroidKeyStore");
        g.init(new KeyGenParameterSpec.Builder(KEY_ALIAS,KeyProperties.PURPOSE_ENCRYPT|KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).setRandomizedEncryptionRequired(true).build());
        return g.generateKey();
    }
    private String decryptKey(String stored)throws Exception{
        if(stored==null||stored.isEmpty())return"";String[] p=stored.split(":",2);Cipher c=Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE,getOrCreateKey(),new GCMParameterSpec(128,Base64.decode(p[0],Base64.NO_WRAP)));
        return new String(c.doFinal(Base64.decode(p[1],Base64.NO_WRAP)),StandardCharsets.UTF_8);
    }
    @Override public void onDestroy(){running=false;try{if(server!=null)server.close();}catch(Exception ignored){}super.onDestroy();}
    @Override public IBinder onBind(Intent intent){return null;}
}
