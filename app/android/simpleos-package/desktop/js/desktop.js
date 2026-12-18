(() => {
"use strict";
const $=(s,r=document)=>r.querySelector(s), bridge=window.SimpleNative||null;
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const call=(name,...args)=>{try{return bridge&&typeof bridge[name]==="function"?bridge[name](...args):null}catch(e){return null}};
const apps=[
{id:"files",name:"Files",icon:"▣",detail:"Browse your files",open:openFiles},
{id:"notes",name:"Notes",icon:"▤",detail:"Write something",open:openNotes},
{id:"smail",name:"Smail",icon:"✉",detail:"Simple messages",open:openSmail},
{id:"webview",name:"WebView 2.0",icon:"◎",detail:"Browse inside SimpleOS",open:openBrowser},
{id:"terminal",name:"Terminal",icon:">_",detail:"Simple commands",open:openTerminal},
{id:"settings",name:"Settings",icon:"⚙",detail:"Customize Simple OS",open:openSettings}
];
let z=10,sequence=0;
const windows=new Map(),layer=$("#window-layer");
function tick(){const t=new Date().toLocaleTimeString([],{hour:"numeric",minute:"2-digit"});$("#top-clock").textContent=t;$("#taskbar-clock").textContent=t}
tick();setInterval(tick,15000);
function loadSettings(){
 const raw=call("getDesktopConfig");try{const c=JSON.parse(raw||"{}");$("#welcome-title").textContent=c.welcome_text||"Your space. Your apps." ;$("#welcome-subtitle").textContent=c.subtitle||"A desktop that belongs to you."}catch{}
 const theme=call("getThemeConfig");try{const t=JSON.parse(theme||"{}"),map={wallpaper_color:"--wallpaper",panel_color:"--panel",accent_color:"--accent",window_surface_color:"--surface",window_titlebar_color:"--window-titlebar",text_color:"--text"};for(const [k,v] of Object.entries(t))if(map[k]&&typeof v==="string"&&/^#[0-9a-f]{3,8}$/i.test(v))document.documentElement.style.setProperty(map[k],v)}catch{}
}
function launchers(){
 for(const app of apps){
  const icon=document.createElement("button");icon.className="desktop-icon";icon.innerHTML='<span class="app-glyph">'+esc(app.icon)+'</span><strong>'+esc(app.name)+'</strong><small>'+esc(app.detail)+'</small>';icon.addEventListener("click",app.open);$("#desktop-icons").append(icon);
  const item=document.createElement("button");item.innerHTML='<span class="app-glyph">'+esc(app.icon)+'</span><strong>'+esc(app.name)+'</strong>';item.addEventListener("click",()=>{$("#start-menu").classList.add("hidden");app.open()});$("#start-apps").append(item);
 }
}
function taskSync(){for(const w of windows.values())w.task.classList.toggle("active",w.el.style.display!=="none"&&Number(w.el.style.zIndex)===z)}
function makeWindow(title,glyph,content,width=540,height=440){
 const id=++sequence,el=document.createElement("section");el.className="os-window";el.style.width="min("+width+"px,calc(100% - 24px))";el.style.height="min("+height+"px,calc(100% - 24px))";el.style.left=Math.min(22+(id%5)*22,Math.max(12,innerWidth-300))+"px";el.style.top=Math.min(18+(id%5)*18,Math.max(12,innerHeight-240))+"px";el.style.zIndex=++z;
 el.innerHTML='<header class="window-titlebar"><span>'+esc(glyph)+'</span><strong class="window-title">'+esc(title)+'</strong><div class="window-controls"><button data-do="min" aria-label="Minimize">—</button><button data-do="max" aria-label="Maximize">□</button><button class="close" data-do="close" aria-label="Close">×</button></div></header><div class="window-body"></div><div class="resize-handle"></div>';
 $(".window-body",el).append(content);layer.append(el);
 const task=document.createElement("button");task.textContent=title;task.addEventListener("click",()=>{if(el.style.display==="none")el.style.display="flex";el.style.zIndex=++z;taskSync()});$("#taskbar-windows").append(task);
 const record={el,task,restore:null};windows.set(id,record);
 el.addEventListener("pointerdown",()=>{el.style.zIndex=++z;taskSync()});
 $(".window-controls",el).addEventListener("click",e=>{const a=e.target.dataset.do;if(a==="close"){el.remove();task.remove();windows.delete(id);taskSync()}else if(a==="min"){el.style.display="none";taskSync()}else if(a==="max"){if(record.restore){Object.assign(el.style,record.restore);record.restore=null}else{record.restore={left:el.style.left,top:el.style.top,width:el.style.width,height:el.style.height};Object.assign(el.style,{left:"8px",top:"8px",width:"calc(100% - 16px)",height:"calc(100% - 16px)"})}}});
 drag(el);resize(el);taskSync();return el;
}
function drag(el){const bar=$(".window-titlebar",el);let start=null;bar.addEventListener("pointerdown",e=>{if(e.target.closest("button"))return;start={x:e.clientX-parseFloat(el.style.left),y:e.clientY-parseFloat(el.style.top)};bar.setPointerCapture(e.pointerId)});bar.addEventListener("pointermove",e=>{if(!start)return;el.style.left=Math.max(0,Math.min(innerWidth-el.offsetWidth,e.clientX-start.x))+"px";el.style.top=Math.max(0,Math.min(innerHeight-el.offsetHeight-58,e.clientY-start.y))+"px"});bar.addEventListener("pointerup",()=>start=null);bar.addEventListener("pointercancel",()=>start=null)}
function resize(el){const h=$(".resize-handle",el);let start=null;h.addEventListener("pointerdown",e=>{start={x:e.clientX,y:e.clientY,w:el.offsetWidth,h:el.offsetHeight};h.setPointerCapture(e.pointerId)});h.addEventListener("pointermove",e=>{if(!start)return;el.style.width=Math.max(260,Math.min(innerWidth-16,start.w+e.clientX-start.x))+"px";el.style.height=Math.max(180,Math.min(innerHeight-74,start.h+e.clientY-start.y))+"px"});h.addEventListener("pointerup",()=>start=null);h.addEventListener("pointercancel",()=>start=null)}
function page(){const p=document.createElement("div");p.className="app-page";return p}
function btn(label,fn,primary=false){const b=document.createElement("button");b.textContent=label;if(primary)b.className="primary";b.addEventListener("click",fn);return b}
function openFiles(initialPath=""){
 const p=page(),bar=document.createElement("div"),list=document.createElement("div");bar.className="app-toolbar";list.className="app-list";let current=initialPath;
 const location=document.createElement("span");location.className="muted";location.style.flex="1";
 bar.append(btn("Back",()=>{const parts=current.split("/").filter(Boolean);parts.pop();current=parts.join("/");refresh()}),location,btn("Import file",()=>call("pickFile")),btn("New folder",()=>{const n=prompt("Folder name");if(n){call("createFolder",current?current+"/"+n:n);refresh()}}),btn("Refresh",refresh));p.append(bar,list);
 function refresh(){location.textContent="/"+current;list.replaceChildren();let items=[];try{items=JSON.parse(call("listFiles",current)||"[]")}catch{}if(!items.length){list.innerHTML='<p class="muted" style="padding:14px">This folder is empty. Import a file or create a folder.</p>';return}items.forEach(f=>{const full=current?current+"/"+f.name:f.name,b=document.createElement("button");b.className="file-row";b.innerHTML='<span>'+(f.directory?"▣":"▤")+'</span><span><strong>'+esc(f.name)+'</strong><small>'+(f.directory?"Folder":(Number(f.size)||0)+" bytes")+'</small></span>';b.addEventListener("click",()=>{if(f.directory){current=full;refresh()}else if(/\.txt$/i.test(f.name))openNotes(full,call("readTextFile",full)||"");else alert("File: "+f.name)});list.append(b)})}
 window.addEventListener("simple-files-updated",refresh);refresh();makeWindow("Files","▣",p,560,470);
}
function openNotes(name=null,value=""){
 const p=page(),bar=document.createElement("div"),editor=document.createElement("textarea");bar.className="app-toolbar";editor.className="notes-editor";editor.placeholder="Start writing…";editor.value=value;
 bar.append(btn("Save note",()=>{const file=name||"Note-"+Date.now()+".txt";const ok=call("writeTextFile",file,editor.value);if(ok===false)alert("Could not save this note.");else{name=file;alert("Saved "+file)}},true),btn("New note",()=>openNotes()));p.append(bar,editor);makeWindow(name||"Notes","▤",p,520,440);
}
function openSmail(){
 const p=page(),bar=document.createElement("div"),list=document.createElement("div");bar.className="app-toolbar";list.className="app-list";bar.append(btn("Refresh",load),btn("Compose",compose,true));p.append(bar,list);
 function load(){list.innerHTML='<p class="muted" style="padding:14px">Loading Smail…</p>';let messages=[];try{messages=JSON.parse(call("getInbox")||"[]")}catch{}list.replaceChildren();if(!messages.length){if(!call("isSignedIn")){const sign=document.createElement("button");sign.textContent="Sign in to Simple Accounts";sign.className="primary";sign.style.margin="14px";sign.addEventListener("click",()=>call("openAccounts"));list.append(sign)}else list.innerHTML='<p class="muted" style="padding:14px">Your inbox is empty.</p>';return}messages.forEach(m=>{const b=document.createElement("button");b.className="message-row";b.innerHTML='<span>✉</span><span><strong>'+esc(m.subject||"(No subject)")+'</strong><small>'+esc(m.sender||"Simple user")+' · '+esc(m.sent_at||"")+'</small></span>';b.addEventListener("click",()=>alert((m.subject||"")+"\n\n"+(m.body||"")));list.append(b)})}
 function compose(){if(!call("isSignedIn")){call("openAccounts");return}const to=prompt("Send to username");if(!to)return;const subject=prompt("Subject")||"",body=prompt("Message")||"",ok=call("sendSmail",to,subject,body);if(ok===false)alert("Smail could not be sent. Check the recipient and try again.");else alert("Smail sent.")}
 load();makeWindow("Smail","✉",p,540,460);
}
function openBrowser(){
 const p=page(),bar=document.createElement("form"),address=document.createElement("input"),frame=document.createElement("iframe"),status=document.createElement("span"),home=document.createElement("div");
 bar.className="app-toolbar";address.type="text";address.placeholder="Search or enter a website address";address.autocomplete="url";address.spellcheck=false;address.style.flex="1";address.style.minWidth="90px";
 const viewer=document.createElement("div");viewer.style.cssText="display:flex;flex-direction:column;min-height:0;height:100%;gap:8px";
 const nav=document.createElement("div");nav.className="app-toolbar";
 const viewport=document.createElement("div");viewport.style.cssText="position:relative;flex:1;min-height:180px;background:#fff;border:1px solid var(--border,#ccd5dc);border-radius:10px;overflow:hidden";
 frame.title="WebView 2.0 webpage";frame.style.cssText="width:100%;height:100%;min-height:180px;border:0;background:white";
 status.className="muted";status.style.cssText="font-size:12px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:36%";
 let history=[],index=-1;
 function setStatus(s){status.textContent=s}
 function normalize(raw){
  const value=String(raw||"").trim();if(!value)return "";
  if(/^https?:\/\//i.test(value))return value;
  if(/^[^\s]+\.[^\s]+$/.test(value))return "https://"+value;
  return "https://www.google.com/search?q="+encodeURIComponent(value);
 }
 function visit(raw,replace=false){
  const url=normalize(raw);if(!url)return;
  try{const parsed=new URL(url);if(parsed.protocol!=="http:"&&parsed.protocol!=="https:")throw Error("Unsupported address");
   if(!replace){history=history.slice(0,index+1);history.push(parsed.href);index=history.length-1}
   address.value=parsed.href;setStatus("Loading "+parsed.hostname);frame.src=parsed.href;sync();
  }catch(e){setStatus("Enter a valid web address");}
 }
 function sync(){back.disabled=index<=0;forward.disabled=index<0||index>=history.length-1}
 const back=btn("←",()=>{if(index>0){index--;address.value=history[index];frame.src=history[index];setStatus("Loading page");sync()}});
 const forward=btn("→",()=>{if(index<history.length-1){index++;address.value=history[index];frame.src=history[index];setStatus("Loading page");sync()}});
 const reload=btn("↻",()=>{try{frame.contentWindow.location.reload()}catch{if(index>=0)frame.src=history[index]}setStatus("Reloading")});
 const go=btn("Go",()=>visit(address.value),true);
 bar.append(back,forward,reload,address,go);bar.addEventListener("submit",e=>{e.preventDefault();visit(address.value)});
 nav.append(status,btn("Home",()=>showHome()));
 function showHome(){
  history=history.slice(0,index+1);history.push("simpleos://home");index=history.length-1;sync();
  frame.srcdoc='<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1"><style>body{font:16px system-ui;margin:0;padding:8vh 7vw;color:#182533;background:#f4f7fa}main{max-width:680px;margin:auto}h1{font-size:34px;margin-bottom:8px}p{color:#586879}form{display:flex;gap:8px;margin:28px 0}input{flex:1;min-width:0;padding:14px;border:1px solid #cbd5df;border-radius:10px;font-size:16px}button{padding:12px 18px;border:0;border-radius:10px;background:#167b62;color:white;font-weight:600}small{color:#657586}</style></head><body><main><h1>WebView 2.0</h1><p>Your web window inside SimpleOS.</p><form id="search"><input id="q" placeholder="Search or enter a website"><button>Go</button></form><small>Some websites block embedded viewing. Those sites may show a blank page or refuse to load.</small></main><script>document.getElementById("search").addEventListener("submit",function(e){e.preventDefault();parent.postMessage({type:"simple-webview-navigate",value:document.getElementById("q").value},"*")})<\/script></body></html>';
  address.value="";setStatus("Home");sync();
 }
 frame.addEventListener("load",()=>{if(index>=0&&history[index]!=="simpleos://home")setStatus("Loaded · "+new URL(history[index]).hostname)});
 frame.addEventListener("error",()=>setStatus("This page could not be embedded"));
 const onMessage=e=>{if(e.source===frame.contentWindow&&e.data?.type==="simple-webview-navigate")visit(e.data.value)};
 window.addEventListener("message",onMessage);
 viewport.append(frame);viewer.append(bar,nav,viewport);p.append(viewer);
 showHome();
 const win=makeWindow("WebView 2.0","◎",p,760,560);
 win.addEventListener("remove",()=>window.removeEventListener("message",onMessage));
}
function openTerminal(){
 const p=page(),out=document.createElement("div"),form=document.createElement("form"),input=document.createElement("input");out.className="terminal-output";out.textContent="Simple OS Terminal\nType help to see available commands.\n";form.className="terminal-form";input.placeholder="Enter a command…";form.append(input,btn("Run",execute,true));form.addEventListener("submit",e=>{e.preventDefault();execute()});
 function execute(){const cmd=input.value.trim();if(!cmd)return;input.value="";out.textContent+="\n> "+cmd+"\n";const l=cmd.toLowerCase();let result="";if(l==="help")result="help · time · pwd · ls · mkdir NAME · echo TEXT · clear";else if(l==="time")result=new Date().toString();else if(l==="pwd")result=call("getOsPath")||"/SimpleOS";else if(l==="ls"||l==="dir")result=call("listFiles")||"[]";else if(l.startsWith("mkdir "))result=call("createFolder",cmd.slice(6))?"Folder created.":"Folder request sent.";else if(l.startsWith("echo "))result=cmd.slice(5);else if(l==="clear"){out.textContent="";return}else result="Unknown command. Type help.";out.textContent+=String(result)+"\n";out.scrollTop=out.scrollHeight}
 p.append(out,form);makeWindow("Terminal",">_",p,500,410);
}
function openSettings(){
 const p=page();[["About Simple OS","The desktop and app interfaces are loaded from the installed Simple OS package."],["Personalization","Themes and desktop settings are stored with your Simple OS files."],["Updates","OS ZIP updates and Android APK updates are separate."]].forEach(([title,desc])=>{const c=document.createElement("section");c.className="settings-card";c.innerHTML="<strong>"+esc(title)+"</strong><p>"+esc(desc)+"</p>";p.append(c)});
 const bar=document.createElement("div");bar.className="app-toolbar";bar.append(btn("Simple Accounts",()=>call("openAccounts")),btn("Update OS",()=>call("checkForOsUpdates"),true),btn("APK updates",()=>call("checkForApkUpdates")));p.append(bar);makeWindow("Settings","⚙",p,490,440);
}
$("#start-button").addEventListener("click",()=>$("#start-menu").classList.toggle("hidden"));$("#update-os-button").addEventListener("click",()=>call("checkForOsUpdates"));$("#quick-settings").addEventListener("click",openSettings);
$("#start-menu").addEventListener("click",e=>{const a=e.target.closest("[data-action]")?.dataset.action;if(a==="update-os")call("checkForOsUpdates");if(a==="settings")openSettings();if(a==="exit")call("exitOs")});
document.addEventListener("pointerdown",e=>{if(!e.target.closest("#start-menu")&&!e.target.closest("#start-button"))$("#start-menu").classList.add("hidden")});
loadSettings();launchers();
})();