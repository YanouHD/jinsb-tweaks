// LiveWallpaper - an animated wallpaper, drawn in WebGL by a WKWebView placed in SpringBoard's wallpaper window.
// This script draws nothing: it places the view, follows the screen and the lock, and sends the settings to the page.
// To add a background, or to understand how it works: GUIDE.md, in this folder.
const TAG = 0x4C5750, inside = typeof __jinsb !== "undefined", T = inside ? __jinsb.tools : null;
const safe = (fn, other) => { try { const v = fn(); return v === undefined ? other : v; } catch (e) { return other; } }, nameOf = o => safe(() => String(o.class()), "?");
const attempt = (what, fn) => { try { fn(); } catch (e) { log(what + ": " + e); } };

// ================ the page ================
// Uniforms: R size in pixels, P pixels per point, T time, Z place (0 locked or shade, 1 home), V motion (0 still, 1 normal),
// S size, A background, B C D colors, H pace of the change (0 to 1 towards home, 0 to -1 towards the lock screen), hour the time of day (0 to 12)
const PAGE = `<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1,viewport-fit=cover">
<style>html,body{margin:0;height:100%;background:transparent;overflow:hidden}canvas{position:fixed;left:0;top:0;width:100%;height:100%;opacity:0;transition:opacity .5s}</style><canvas id=c></canvas>
<script type=x id=common>#version 300 es
precision highp float; precision highp int;
uniform vec2 R; uniform float P,T,Z,H,V,S,hour; uniform vec3 A,B,C,D; out vec4 o;
uvec3 pcg(uvec3 v){v=v*1664525u+1013904223u;v.x+=v.y*v.z;v.y+=v.z*v.x;v.z+=v.x*v.y;v^=v>>16u;v.x+=v.y*v.z;v.y+=v.z*v.x;v.z+=v.x*v.y;return v;}
vec3 h33(vec3 p){return vec3(pcg(uvec3(ivec3(floor(p))+32768))>>8u)/16777215.;}
float g(vec3 i,vec3 f,vec3 e){return dot(h33(i+e)*2.-1.,f-e);}
float gn(vec3 p){vec3 i=floor(p),f=p-i,u=f*f*f*(f*(f*6.-15.)+10.);vec2 e=vec2(0,1);
 return mix(mix(mix(g(i,f,e.xxx),g(i,f,e.yxx),u.x),mix(g(i,f,e.xyx),g(i,f,e.yyx),u.x),u.y),mix(mix(g(i,f,e.xxy),g(i,f,e.yxy),u.x),mix(g(i,f,e.xyy),g(i,f,e.yyy),u.x),u.y),u.z);}
vec3 pal(float x){x=clamp(x,0.,1.);return x<.5?mix(B,C,smoothstep(0.,1.,x*2.)):mix(C,D,smoothstep(0.,1.,x*2.-1.));}
vec2 uv(float z){return (gl_FragCoord.xy-.5*R)/(P*390.*S*mix(1.,z,Z));}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
vec2 scr(){return (gl_FragCoord.xy-.5*R)/min(R.x,R.y)/S;}
void done(vec3 c){c+=(h33(vec3(gl_FragCoord.xy,7.)).x-.5)/180.*smoothstep(0.,.03,max(c.r,max(c.g,c.b)));o=vec4(clamp(c,0.,1.),1.);}
</script>
<script type=x id=smooth>#version 300 es
precision highp float; uniform sampler2D X; uniform vec2 R,Q; out vec4 o;
// Enlarges the drawing to the real pixels of the screen with smooth curves (cubic B-spline, in four reads), so that slanted edges show no steps.
void main(){
 vec2 p=gl_FragCoord.xy/R*Q,i=floor(p-.5)+.5,f=p-i,f2=f*f,f3=f2*f,a=1.-3.*f+3.*f2-f3,b=4.-6.*f2+3.*f3,d=f3,c=1.+3.*f+3.*f2-3.*f3,l=i-1.+b/(a+b),h=i+1.+d/(c+d),k=(a+b)/6.;
 vec3 s=mix(mix(texture(X,h/Q),texture(X,vec2(l.x,h.y)/Q),k.x),mix(texture(X,vec2(h.x,l.y)/Q),texture(X,l/Q),k.x),k.y).rgb;
 o=vec4(mix(s,texture(X,p/Q).rgb,.3),1.);}
</script>
__SHADERS__
<script>
'use strict';const K=document.getElementById('c'),q=i=>document.getElementById(i).textContent,N=['R','P','T','Z','V','S','A','B','C','D','H','hour'];
let g,pr={},buf=null,tw=0,th=0,cfg=__CFG__,run=false,eco=false,seq=0,v=0,T=40+Math.random()*400,z=null,zv=0,prev=0,raf=0,late=0,guard=0,total=0,err='',frames=0,mark=0,fps=0,home=0;
function open(){g=K.getContext('webgl2',{alpha:false,antialias:false,depth:false,stencil:false,powerPreference:'low-power'});pr={};buf=null;tw=0;if(!g){err='no WebGL 2';return}
 const b=g.createBuffer();g.bindBuffer(g.ARRAY_BUFFER,b);g.bufferData(g.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),g.STATIC_DRAW);g.enableVertexAttribArray(0);g.vertexAttribPointer(0,2,g.FLOAT,false,0,0);
 g.bindTexture(g.TEXTURE_2D,g.createTexture());for(const k of [g.TEXTURE_MIN_FILTER,g.TEXTURE_MAG_FILTER])g.texParameteri(g.TEXTURE_2D,k,g.LINEAR);for(const k of [g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE)}
// The drawing goes to a texture of W x H pixels, which the "smooth" shader then enlarges to the screen
function target(W,H){if(tw===W&&th===H)return;tw=W;th=H;const t=g.getParameter(g.TEXTURE_BINDING_2D);g.texImage2D(g.TEXTURE_2D,0,g.RGBA8,W,H,0,g.RGBA,g.UNSIGNED_BYTE,null);if(!buf)buf=g.createFramebuffer();g.bindFramebuffer(g.FRAMEBUFFER,buf);g.framebufferTexture2D(g.FRAMEBUFFER,g.COLOR_ATTACHMENT0,g.TEXTURE_2D,t,0)}
function program(n){if(pr[n])return pr[n];const p=g.createProgram(),s=(t,x)=>{const h=g.createShader(t);g.shaderSource(h,x);g.compileShader(h);if(!g.getShaderParameter(h,g.COMPILE_STATUS)&&!g.isContextLost())err=n+': '+g.getShaderInfoLog(h);g.attachShader(p,h)};
 s(g.VERTEX_SHADER,'#version 300 es\\nlayout(location=0) in vec2 a;void main(){gl_Position=vec4(a,0.,1.);}');s(g.FRAGMENT_SHADER,n==='smooth'?q(n):q('common')+q(n));g.linkProgram(p);const u={};for(const k of [...N,'Q'])u[k]=g.getUniformLocation(p,k);return pr[n]={p,u}}
function draw(){if(!g||g.isContextLost())return;const w=innerWidth,h=innerHeight;if(!w||!h)return;const d=Math.min(devicePixelRatio||1,3),s=Math.min(d,cfg.base*cfg.q),W=Math.round(w*s),H=Math.round(h*s),fine=cfg.q>=1&&s<d,X=fine?Math.round(w*d):W,Y=fine?Math.round(h*d):H;if(K.width!==X||K.height!==Y){K.width=X;K.height=Y}if(fine)target(W,H);g.bindFramebuffer(g.FRAMEBUFFER,fine?buf:null);g.viewport(0,0,W,H);
 const {p,u}=program(cfg.scene);g.useProgram(p);g.uniform2f(u.R,W,H);g.uniform1f(u.P,s);g.uniform1f(u.T,T);g.uniform1f(u.Z,z);g.uniform1f(u.V,v*v*(3-2*v));g.uniform1f(u.H,Math.max(-1,Math.min(1,zv/(.368*(home?cfg.pace:cfg.lock)))));g.uniform1f(u.S,cfg.size);if(u.hour){const n=new Date;g.uniform1f(u.hour,n.getHours()%12+n.getMinutes()/60+n.getSeconds()/3600)}['A','B','C','D'].forEach((k,i)=>g.uniform3fv(u[k],cfg.colors[i]));g.drawArrays(g.TRIANGLES,0,3);
 if(fine){const f=program('smooth');g.bindFramebuffer(g.FRAMEBUFFER,null);g.viewport(0,0,X,Y);g.useProgram(f.p);g.uniform2f(f.u.R,X,Y);g.uniform2f(f.u.Q,W,H);g.drawArrays(g.TRIANGLES,0,3)}
 frames++;total++;K.style.opacity=1}
function report(){document.title=seq+'|'+JSON.stringify({run,eco,v:+v.toFixed(2),n:total,t:+T.toFixed(3),late,fps,z:+(z||0).toFixed(2),w:innerWidth,h:innerHeight,px:K.width,vis:document.visibilityState,err})}
const RAMP=.6;                                   // seconds, to stop as well as to start again
// Should iOS stop calling requestAnimationFrame while the wallpaper can still be seen, a timer takes over
const frame=n=>{late=0;tick(n)},check=()=>{const n=performance.now();if(raf&&n-prev>(late>3?25:200)){cancelAnimationFrame(raf);late++;tick(n)}};
function tick(n){raf=0;let dt=(n-prev)/1000;const ramp=(run?v<1:v>0)||z!==home,most=eco?Math.min(30,cfg.fps):ramp?Math.max(60,cfg.fps):cfg.fps;if(dt<.9/most){raf=requestAnimationFrame(frame);return}
 prev=n;dt=Math.min(Math.max(dt,0),ramp?.05:.12);v=run?Math.min(1,v+dt/RAMP):Math.max(0,v-dt/RAMP);const e=v*v*(3-2*v);T+=dt*e*cfg.speed;
 const a=home-z,w=home?cfg.pace:cfg.lock;zv+=(w*w*a-2*w*zv)*dt;z+=zv*dt;if(Math.abs(a)<5e-4&&Math.abs(zv)<5e-4){z=home;zv=0}      // a damped spring: it turns around without a jolt
 draw();if(n-mark>2000){fps=Math.round((frames)*1000/(n-mark));frames=0;mark=n}
 if(z!==home||(run?cfg.speed>0||v<1:v>0))raf=requestAnimationFrame(frame);else{clearInterval(guard);guard=0;report()}}
function wake(){if(raf)return;if(!guard)guard=setInterval(check,33);prev=performance.now();mark=prev;frames=0;if(v===0&&T>20000)T=40;raf=requestAnimationFrame(frame)}
window.LW=(s,c,r,h,k,t)=>{seq=s;eco=!!k;if(z===null&&t){T=t;K.style.transition="none"}if(c)cfg=c;home=h;if(z===null)z=home;run=r;if(document.hidden){if(t)T=t;z=home;zv=0;v=r?1:0}if(!raf)draw();if(run||v>0||z!==home)wake();report()};
K.addEventListener('webglcontextlost',e=>{e.preventDefault()});K.addEventListener('webglcontextrestored',()=>{open();draw()});addEventListener('resize',()=>{if(!raf)draw()});
open();report();setInterval(()=>{if(raf)report()},1000);
</script>`;

// ================ settings ================
/* Backgrounds may come from other authors: the title, author, address and licence of each one are in its "credit" field.
Those marked MIT are under these terms:
Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */
// The backgrounds (backgrounds/<name>/config.json and shader.glsl) and the palettes (palettes.json) are put here by build.py.
const SCENES = __BACKGROUNDS__, PALETTES = __PALETTES__;
const page = () => PAGE.replace("__SHADERS__", () => SCENES.map(s => "<script type=x id=" + s.id + ">" + s.glsl + "</script>").join("\n")).replace("__CFG__", () => JSON.stringify(config));
const hex = (s, other) => { let m = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(String(s || "").trim()); if (!m) { if (other) { log("unreadable color, the default one is used"); return hex(other); } return [0, 0, 0]; } m = m[1].length === 3 ? m[1].replace(/./g, "$&$&") : m[1]; return [0, 2, 4].map(i => +(parseInt(m.slice(i, i + 2), 16) / 255).toFixed(4)); };
const num = (key, lo, hi, other) => { const v = pref(key); return v === null || v === "" || !isFinite(Number(v)) ? other : Math.min(hi, Math.max(lo, Number(v))); };
function settings() {
  const scene = SCENES.find(s => s.title === String(pref("scene"))) || SCENES[0], name = String(pref("colors")), own = ["#0B1020", "#3A6FF7", "#8B5CF6", "#F5B5E0"];
  const colors = name === "Custom" ? own.map((c, i) => hex(pref("color" + i), c)) : (PALETTES[name] || scene.colors).map(c => hex(c)), q = { "Low": 0.65, "High": 2 }[String(pref("quality"))] || 1, fps = { "30 Hz": 30, "120 Hz": 120 }[String(pref("rate"))] || 60;
  return { scene: scene.id, base: scene.base, pace: scene.pace, lock: scene.lock, colors, speed: num("tempo", 0, 3, 1), size: num("size", 0.5, 2, 1), q, fps };
}

// ================ the view ================
let on = true, config = null, shown = [], spare = [], seq = 0, lastT = 0;
const windows = () => (cls("UIWindow").allWindowsIncludingInternalWindows_onlyVisibleWindows_(true, false) || []).filter(w => /Wallpaper/i.test(nameOf(w))).map(w => [w, w.isHidden() ? 1 : 0]).sort((a, b) => a[1] - b[1]).slice(0, 2).map(x => x[0]);       // the visible ones first
// WebKit keeps to 60 frames a second, even on a 120 Hz display. This is decided when the view is made.
function unlock120(conf) {
  const P = cls("WKPreferences"), f = (safe(() => P._features(), null) || []).find(f => /Near60FPS/i.test(String(safe(() => f.key(), "")))); if (!f) { log("120 Hz: WebKit's option was not found"); return; }
  conf.preferences().call("_setEnabled:forFeature:", false, f);
}
function webView(frame) {
  if (!cls("WKWebView")) T.C("dlopen", T.mem("/System/Library/Frameworks/WebKit.framework/WebKit"), 2n); if (!cls("WKWebView")) throw new Error("WebKit does not load");
  const conf = cls("WKWebViewConfiguration").alloc().init(), key = "_setAlwaysRunsAtForegroundPriority:"; conf.setWebsiteDataStore_(cls("WKWebsiteDataStore").nonPersistentDataStore()); if (safe(() => conf.respondsToSelector_(key), false)) conf.call(key, true);
  if (config.fps > 60) attempt("120 Hz", () => unlock120(conf));
  const v = cls("WKWebView").alloc().initWithFrame_configuration_(frame, conf), clear = cls("UIColor").clearColor(); v.setOpaque_(false); v.setBackgroundColor_(clear); v.scrollView().setBackgroundColor_(clear);       // the real wallpaper stays visible until the first frame
  v.scrollView().setScrollEnabled_(false); v.scrollView().setContentInsetAdjustmentBehavior_(2); v.setTag_(TAG); v.setUserInteractionEnabled_(false); v.setAutoresizingMask_(18);
  v.layer().setZPosition_(1); return v;       // drawn above its neighbours, even those iOS adds after it
}
const load = s => { s.view.loadHTMLString_baseURL_(page(), null); s.sent = ""; s.at = 0; s.loaded = Date.now(); };
function drop(s) { safe(() => s.view.stopLoading()); safe(() => s.view.removeFromSuperview()); }
function remove() { restore(); [...shown, ...spare].forEach(drop); shown = []; spare = []; }
const paint = s => { s.back = config.colors; s.view.setBackgroundColor_(cls("UIColor").colorWithRed_green_blue_alpha_(...config.colors[0], 1)); };
function arrange() {                             // one view in each wallpaper window, above what iOS puts there
  if (!on || !config) { remove(); return; } const list = windows(); let moved = false;
  shown = shown.filter(s => { if (list.some(w => w.isEqual_(s.window))) return true; if (spare.length) drop(s); else spare.push(s); return false; });       // kept: a new page would take a second to show up
  for (const w of list) {
    const b = w.bounds(), frame = [0, 0, b[2], b[3]]; let s = shown.find(s => s.window.isEqual_(w));
    if (s) { const in_ = safe(() => s.view.superview(), null); if (!in_ || !in_.isEqual_(w)) { s.view.setFrame_(frame); w.addSubview_(s.view); } continue; }
    moved = true; s = spare.pop(); if (s) { s.window = w; s.view.setFrame_(frame); w.addSubview_(s.view); shown.push(s); continue; }
    s = { window: w, view: webView(frame), tries: 0 }; if (lastT) paint(s); shown.push(s); w.addSubview_(s.view); load(s);
  }
  if (moved) { restore(); turnAll(); } else clean();       // the mirrors follow the new view
}
function send() {                                // what the page has to know; it answers in its title, and what got lost is sent again
  for (const s of shown) {
    const title = String(safe(() => s.view.title(), "") || ""); if (!title) continue; const slow = inApp && home || safe(() => s.window.isHidden(), false) ? 1 : 0, state = JSON.stringify([config, lit, home ? 1 : 0, slow]), heard = s.seq && title.startsWith(s.seq + "|");
    if (heard && Date.now() - s.loaded > 2500 && s.back !== config.colors) paint(s);       // should iOS take the picture away for a moment, this color shows, not the old wallpaper
    const d = safe(() => JSON.parse(title.slice(title.indexOf("|") + 1)), {}); if (d.t && heard && d.vis === "visible") lastT = d.t;       // another page starts from the same place
    if (d.err && d.err !== s.err) { s.err = d.err; log("page: " + d.err); }
    if (state === s.sent && (heard || Date.now() - s.at < 1000)) continue; const same = s.config === config && heard; s.seq = ++seq; s.sent = state; s.at = Date.now(); s.config = config;
    s.view.evaluateJavaScript_completionHandler_("window.LW&&LW(" + s.seq + "," + (same ? "null" : JSON.stringify(config)) + "," + lit + "," + (home ? 1 : 0) + "," + slow + "," + lastT + ")", null);
  }
}
// While the lock screen comes in, and behind its blurs, iOS shows a mirror of the wallpaper (PBUIPortalReplicaEffectView, with
// a _UIPortalView): it copies the original wallpaper, which is under our view. It is given our view to copy instead.
let mirrors = [], giving = false, done = new WeakSet(); const MIRROR = "PBUIPortalReplicaEffectView";
const ours = source => { const w = source && safe(() => source.window(), null), s = w && shown.find(s => s.window.isEqual_(w)); return s && !source.isEqual_(s.view) ? s.view : null; };
function turn_(replica) {                        // layoutSubviews comes here often during a transition: a mirror already turned costs nothing
  if (!on || !config || done.has(replica)) return;
  for (const portal of replica.subviews() || []) { if (nameOf(portal) !== "_UIPortalView") continue; const source = safe(() => portal.sourceView(), null), view = ours(source); if (!view) continue;
    mirrors = mirrors.filter(m => !m.portal.isEqual_(portal)); mirrors.push({ portal, source }); portal.setSourceView_(view); done.add(replica); }
}
const turnAll = () => { for (const v of views(MIRROR)) safe(() => turn_(v)); };
function clean() { if (mirrors.length) mirrors = mirrors.filter(m => safe(() => m.portal.superview(), null)); }
function restore() { giving = true; for (const m of mirrors) safe(() => m.portal.setSourceView_(m.source)); giving = false; mirrors = []; done = new WeakSet(); }
function revive() {                              // iOS may end the page's process: the page is then loaded again
  for (const s of shown) { if (Date.now() - s.loaded < 8000) continue; if (safe(() => s.view._webProcessIdentifier(), 1) !== 0) { if (Date.now() - s.loaded > 600000) s.tries = 0; continue; } if (s.tries++ < 5) load(s); }
}

// ================ the screen ================
// Seen on an iPhone Duo, iOS 27.2.1: lockUIFromSource: only comes for a real lock; lockstate and lockcomplete also come
// for the notification shade, where isUILocked turns true as well. The state of BLSBacklight: 2 on, 1 always-on, 0 off.
const shared = n => cls(n).sharedInstance(), app = cls("UIApplication") && cls("UIApplication").sharedApplication();
const AUTH = [() => app.authenticationController().isAuthenticated(), () => shared("SBLockScreenManager")._userAuthController().isAuthenticated()];
let lit = true, litAt = 0, back = null, locked = null, auth = null, home = true, inApp = false, busyUntil = 0, waking = 0, hint = null, hintUntil = 0;
const busy = ms => { busyUntil = Math.max(busyUntil, Date.now() + ms); };
const backlight = () => { const v = safe(() => cls("BLSBacklight").sharedBacklight().backlightState(), null); return typeof v === "number" ? v : null; };
const authNow = () => { for (const f of AUTH) { const v = safe(f, null); if (typeof v === "boolean") return v; } return null; };
const homeWindow = () => (cls("UIWindow").allWindowsIncludingInternalWindows_onlyVisibleWindows_(true, false) || []).filter(w => nameOf(w) === "SBHomeScreenWindow");
function light(now) { if (lit === now) return; lit = now; litAt = Date.now(); hint = null; if (now) waking = 0; else home = false; busy(4000); safe(send); }
function sheet(down, sure) {                     // the shade moves: the zoom starts at once, and corrects itself if the gesture is cancelled
  if (!lit) return; hint = down; hintUntil = Date.now() + (sure ? 1500 : 10000); busy(3000); safe(look); safe(send);
}
function look() {
  const b = backlight(), l = safe(() => shared("SBLockScreenManager").isUILocked(), null), a = authNow(), was = { back, locked, home }; back = b; locked = l; auth = a;
  if (b !== null) {
    if (b === 2) waking = 0; if (lit && b < 2 && (l === true || b === 0) && Date.now() > waking) light(false); else if (!lit && b === 2 && was.back !== null && was.back < 2) light(true);
  }
  if (!lit && (was.locked === true && l === false || l === false && a !== false && b !== 1 && b !== 0 && Date.now() - litAt > 3000)) light(true);       // unlocked, or the lock was cancelled
  if (hint !== null && ((l !== null && l === hint && hintUntil - Date.now() < 1500) || Date.now() > hintUntil)) hint = null;
  home = lit && (hint !== null ? !hint : l !== true); if (home !== was.home) busy(3000);
}
let homes = [], homesAt = 0;
function apps() {                                // is an app in front of the Home Screen?
  if (Date.now() - homesAt > 20000) { homes = safe(homeWindow, []); homesAt = Date.now(); }
  inApp = home && (safe(() => !!app._accessibilityFrontMostApplication(), false) || (homes.length > 0 && homes.every(w => w.isHidden())));
}
const V = "coverSheetSlidingViewController:", SHADE = "SBCoverSheetPresentationManager";
const SIGNALS = [
  ["SBLockScreenManager", "lockUIFromSource:withOptions:", () => light(false)], ["SBLockScreenManager", "lockUIFromSource:withOptions:completion:", () => light(false)],
  ["SBBacklightController", "turnOnScreenFullyWithBacklightSource:", () => { if (lit || Date.now() - litAt < 400) return; light(true); waking = Date.now() + 3000; }],       // the state of the screen only follows a second later
  [SHADE, V + "prepareForPresentationTransitionForUserGesture:", () => sheet(true, false)],
  [SHADE, V + "prepareForDismissalTransitionForReversingTransition:forUserGesture:", () => { if (auth !== false) sheet(false, false); }],
  [SHADE, V + "committingToEndPresented:", a => sheet(!!a[1], true)],
];
function listen() {
  const put = (c, sel, fn) => { if (!safe(() => hook(c, sel, fn), false)) log("not on this iOS: " + c + " " + sel); };
  for (const [c, sel, fn] of SIGNALS) { if (safe(() => cls(c).instancesRespondToSelector_(sel), false)) put(c, sel, (self, orig, ...args) => { safe(() => fn(args)); return orig(); }); else log("not on this iOS: " + c + " " + sel); }
  for (const n of ["lockstate", "hasBlankedScreen"]) safe(() => onPost("com.apple.springboard." + n, () => { look(); if (back === null && auth === null && n === "hasBlankedScreen" && Date.now() - litAt > 300) light(!lit); send(); }));
  for (const sel of ["didMoveToWindow", "layoutSubviews"]) put(MIRROR, sel, (self, orig) => { orig(); safe(() => turn_(self)); });
  put("_UIPortalView", "setSourceView:", (self, orig, source) => {       // iOS sets its source again: ours takes its place
    const up = source && shown.length && !giving ? safe(() => self.superview(), null) : null, view = up && nameOf(up) === MIRROR ? ours(source) : null; if (!view) return orig();
    mirrors = mirrors.filter(m => !m.portal.isEqual_(self)); mirrors.push({ portal: self, source }); orig(view);
  });
}

// ================ start ================
let turn = 0; const refresh = () => { const was = config; config = settings(); if (was && (was.fps > 60) !== (config.fps > 60)) remove(); arrange(); send(); };
if (!inside) log("LiveWallpaper needs \"Stay without jinsb\" (gear of the Log tab): nothing was started");
else {
  listen(); attempt("start", () => { look(); refresh(); turnAll(); });
  onPrefs(() => attempt("settings", refresh));
  onSwitch(now => { on = now; if (now) { lit = true; attempt("switch", () => { look(); refresh(); turnAll(); }); } else remove(); });
  // All of this runs on SpringBoard's main thread, the one of iOS's animations: as little as possible, and never the list of windows
  // during a transition. The signals do the work; this only makes up for what they may have missed.
  every(0.25, () => {
    turn++; if (!config || !on) return; const close = Date.now() < busyUntil; if (!close && !inApp && turn % (lit ? 2 : 8)) return;
    attempt("watch", () => { look(); if (inApp || (!close && turn % 4 === 0)) apps(); send(); if (!close && turn % 16 === 0) { arrange(); revive(); } });
  });
}
