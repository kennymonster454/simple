(() => {
"use strict";
const $=(s,r=document)=>r.querySelector(s), bridge=window.SimpleNative||null;
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const call=(name,...args)=>{try{return bridge&&typeof bridge[name]==="function"?bridge[name](...args):null}catch(e){return null}};
const apps=[
{id:"files",name:"Files",icon:"▣",detail:"Browse your files",open:openFiles},
{id:"notes",name:"Notes",icon:"▤",detail:"Write something",open:openNotes},
{id:"smail",name:"Smail",icon:"✉",detail:"Simple messages",open:openSmail},
{id:"webview",name:"WebView 2.0",icon:"◎",detail:"Browse inside SimpleOS",open:openWebView},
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
function openWebView(){
 const p=page(),bar=document.createElement("div"),address=document.createElement("input"),viewport=document.createElement("div");
 bar.className="app-toolbar";
 address.type="url";address.value="https://www.google.com";address.placeholder="Search or enter a website";address.style.flex="1";address.style.minWidth="120px";
 viewport.className="browser-frame";viewport.style.position="relative";viewport.style.overflow="hidden";
 const back=btn("←",()=>call("webViewBack")),forward=btn("→",()=>call("webViewForward")),reload=btn("↻",()=>call("webViewReload"));
 function navigate(){let value=address.value.trim();if(!value)return;if(!/^https?:\/\//i.test(value))value=/\s/.test(value)?"https://www.google.com/search?q="+encodeURIComponent(value):"https://"+value;try{const parsed=new URL(value);if(parsed.protocol!=="http:"&&parsed.protocol!=="https:")throw Error();address.value=parsed.href;lastUrl=parsed.href;call("navigateWebView",parsed.href)}catch{alert("Enter a valid website address.")}}
 const go=btn("Go",navigate,true);address.addEventListener("keydown",e=>{if(e.key==="Enter"){e.preventDefault();navigate()}});
 bar.append(back,forward,reload,address,go);p.append(bar,viewport);
 const win=makeWindow("WebView 2.0","◎",p,760,560);
 let lastUrl="";
 const onWebUrl=e=>{if(typeof e.detail==="string"&&e.detail){lastUrl=e.detail;address.value=e.detail}};
 window.addEventListener("simple-webview-url",onWebUrl);
 function sync(){
  if(!win.isConnected){call("closeWebView");clearInterval(timer);window.removeEventListener("simple-webview-url",onWebUrl);if(observer)observer.disconnect();return}
  const active=win.style.display!=="none"&&Number(win.style.zIndex)===z;
  if(!active){call("hideWebView");return}
  const r=viewport.getBoundingClientRect();
  if(r.width<40||r.height<40)return;
  call("showWebView",lastUrl||address.value,r.left,r.top,r.width,r.height);
 }
 const timer=setInterval(sync,120);
 const initial=address.value;
 lastUrl=initial;
 call("showWebView",initial,viewport.getBoundingClientRect().left,viewport.getBoundingClientRect().top,viewport.getBoundingClientRect().width,viewport.getBoundingClientRect().height);
 const observer=window.ResizeObserver?new ResizeObserver(sync):null;if(observer){observer.observe(viewport);observer.observe(win)}
 address.addEventListener("change",()=>{if(/^https?:\/\//i.test(address.value))lastUrl=address.value});
 win.addEventListener("pointerup",sync);window.addEventListener("resize",sync);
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
const ladder=$("#taskbar-ladder"),ladderMenu=$("#taskbar-menu"),ladderToggle=$("#taskbar-menu-button");
function setLadder(open){ladder.classList.toggle("open",open);ladderToggle.setAttribute("aria-expanded",String(open));ladderMenu.setAttribute("aria-hidden",String(!open));ladderToggle.setAttribute("aria-label",open?"Close taskbar menu":"Open taskbar menu")}
ladderToggle.addEventListener("click",()=>setLadder(!ladder.classList.contains("open")));
$("#start-button").addEventListener("click",()=>{setLadder(false);$("#start-menu").classList.toggle("hidden")});
$("#update-os-button").addEventListener("click",()=>{setLadder(false);call("checkForOsUpdates")});
$("#quick-settings").addEventListener("click",()=>{setLadder(false);openSettings()});
$("#start-menu").addEventListener("click",e=>{const a=e.target.closest("[data-action]")?.dataset.action;if(a==="update-os")call("checkForOsUpdates");if(a==="settings")openSettings();if(a==="exit")call("exitOs")});
document.addEventListener("pointerdown",e=>{if(!e.target.closest("#start-menu")&&!e.target.closest("#start-button"))$("#start-menu").classList.add("hidden");if(!e.target.closest("#taskbar-ladder"))setLadder(false)});
document.addEventListener("keydown",e=>{if(e.key==="Escape"){setLadder(false);$("#start-menu").classList.add("hidden")}});
loadSettings();launchers();
})();