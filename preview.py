#!/usr/bin/env python3
"""Previews the backgrounds of LiveWallpaper in a browser: python3 preview.py, then open the address shown.

The real code of the tweak is used (the page, the backgrounds, the settings); only the iPhone is simulated.
Reload the browser page after each change to a background, to tweak.js or to package.json.
"""
import html, http.server, json, sys
from pathlib import Path

sys.dont_write_bytecode = True
import build as source

TWEAK = Path(__file__).resolve().parent / "tweaks" / "LiveWallpaper"
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8000
PAGE = """<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width"><title>LiveWallpaper</title>
<style>body{margin:0;font:14px system-ui;background:#1b1c1f;color:#eee;display:flex;gap:24px;padding:24px;flex-wrap:wrap}
iframe{border:0;border-radius:36px;background:#000}form{width:300px;display:grid;gap:10px;align-content:start}label{display:grid;gap:3px}
button,select,input{font:inherit}button{padding:8px;border-radius:8px;border:0;background:#3a6ff7;color:#fff}pre{white-space:pre-wrap;color:#ff9b9b;margin:0}</style>
<iframe id=f></iframe><form id=o onsubmit="return false"><label>Screen<select id=size><option value="466,678">Outer, 466 x 678<option value="669,951">Inner, 669 x 951</select></label>
<button data-do=lock>Lock</button><button data-do=wake>Wake (lock screen)</button><button data-do=home>Go to the Home Screen</button><button data-do=shade>Pull the shade down</button><span id=state></span><pre id=err></pre></form>
<script>const PREFS = __PREFS__, SOURCE = __SOURCE__;
const $ = i => document.getElementById(i), values = {}; let seq = 0, run = true, home = 1, W;
const api = new Function("pref", "log", SOURCE + "\\n;let config=null;return () => { config = settings(); return [config, page()]; }")(k => k in values ? values[k] : null, console.log);
const send = full => { const c = api()[0]; W.LW(++seq, full ? c : null, run, home, 0, 0); };
const load = () => { const [w, h] = $("size").value.split(",").map(Number); $("f").style.width = w + "px"; $("f").style.height = h + "px"; $("f").onload = () => { W = $("f").contentWindow; send(true); }; $("f").srcdoc = api()[1]; };
for (const p of PREFS) { if (!p.key) continue; values[p.key] = p.default; const l = document.createElement("label"), i = document.createElement(p.kind === "choice" ? "select" : "input"); l.textContent = p.title;
  if (p.kind === "choice") i.innerHTML = p.options.map(o => "<option>" + o).join(""); else i.type = { slider: "range", switch: "checkbox", text: "text" }[p.kind]; for (const k of ["min", "max", "step"]) if (k in p) i[k] = p[k];
  if (p.kind === "switch") i.checked = p.default; else i.value = p.default; i.oninput = () => { values[p.key] = p.kind === "switch" ? i.checked : p.kind === "slider" ? +i.value : i.value; send(true); }; l.append(i); $("o").append(l); }
$("size").onchange = load; $("o").onclick = e => { const d = e.target.dataset.do; if (!d) return; [run, home] = { lock: [false, 0], wake: [true, 0], home: [true, 1], shade: [true, 0] }[d]; send(false); };
setInterval(() => { try { const t = JSON.parse($("f").contentDocument.title.replace(/^\\d+\\|/, "")); $("state").textContent = (t.run ? "running" : "stopped") + ", Z " + t.z + ", V " + t.v + ", " + t.fps + " fps"; $("err").textContent = t.err; } catch (e) {} }, 300);
load();</script>"""


def build():
    prefs, script = source.assemble(TWEAK, source.load(TWEAK / "package.json"))
    code = script[script.index("const PAGE ="):script.index("// ================ the view")]
    safe = lambda v: json.dumps(v).replace("</", "<\\/")
    return PAGE.replace("__PREFS__", safe(prefs)).replace("__SOURCE__", safe(code)).encode("utf-8")


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        found = self.path.split("?")[0] == "/"
        try:
            body = build() if found else b""
        except SystemExit as e:  # a mistake in a file: shown in the page
            body = f"<!doctype html><meta charset=utf-8><pre>{html.escape(str(e))}</pre>".encode("utf-8")
        self.send_response(200 if found else 404)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    print(f"Preview: http://localhost:{PORT} (Ctrl-C to stop)")
    try:
        http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
    except KeyboardInterrupt:
        pass
