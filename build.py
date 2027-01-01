#!/usr/bin/env python3
"""Builds docs/ (the source jinsb reads) from source.json and tweaks/.

One folder per tweak: tweaks/<Name>/package.json, tweak.js, icon.png (optional).
LiveWallpaper also has one folder per background: backgrounds/<name>/config.json and shader.glsl (see its GUIDE.md).
"""
import hashlib, json, re, shutil, sys, unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "docs"
KINDS = {"switch", "slider", "text", "choice", "note"}
LIMIT = 196608  # beyond that, jinsb does not keep the script in SpringBoard
OWN, CUSTOM = "From the background", "Custom"  # the two color choices tweak.js understands
INDEX = ("id", "name", "version", "author", "description", "section", "only", "app")


def die(msg):
    sys.exit(f"build: {msg}")


def load(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        die(f"{path.relative_to(ROOT)}: {e}")


def dump(data):
    return (json.dumps(data, ensure_ascii=False, indent=1) + "\n").encode("utf-8")


def read_backgrounds(folder, default):
    """The backgrounds, the default one first. Any mistake in a file stops here rather than on the iPhone."""
    backgrounds, ids, titles = [], {"c", "common"}, set()
    for d in sorted(p for p in (folder / "backgrounds").iterdir() if p.is_dir()):
        f, where = load(d / "config.json"), f"{folder.name}/backgrounds/{d.name}"
        if not re.fullmatch(r"[a-z]+", str(f.get("id", ""))) or f["id"] in ids:
            die(f'{where}: "id" must be unique, in lowercase letters (neither "c" nor "common")')
        if not isinstance(f.get("title"), str) or not f["title"] or f["title"] in titles:
            die(f'{where}: "title" is missing or already used')
        f.setdefault("lock", f.get("pace"))
        for key, lo, hi in (("base", 0.1, 3), ("pace", 0.5, 20), ("lock", 0.5, 20)):
            if type(f.get(key)) not in (int, float) or not lo <= f[key] <= hi:
                die(f'{where}: "{key}" must be a number from {lo} to {hi}')
        colors = f.get("colors")
        if not isinstance(colors, list) or len(colors) != 4 or not all(re.fullmatch(r"#[0-9A-Fa-f]{6}", str(c)) for c in colors):
            die(f'{where}: "colors" must hold four "#RRGGBB" colors')
        try:
            glsl = (d / "shader.glsl").read_text(encoding="utf-8")
        except OSError:
            die(f"{where}: shader.glsl is missing")
        if "void main" not in glsl or "done(" not in glsl or "</script" in glsl.lower():
            die(f"{where}: shader.glsl needs a void main() that ends with done(), without </script>")
        glsl = re.sub(r"/\*.*?\*/|//[^\n]*", " ", glsl, flags=re.S)  # comments stay here, the author and the licence are in "credit"
        ids.add(f["id"])
        titles.add(f["title"])
        backgrounds.append({**{k: f[k] for k in ("id", "title", "base", "pace", "lock", "colors", "credit") if k in f}, "glsl": "\n" + re.sub(r"\s*\n\s*", "\n", glsl).strip()})
    if default not in titles:
        die(f'{folder.name}: the default background "{default}" does not exist')
    return sorted(backgrounds, key=lambda f: (f["title"] != default, unicodedata.normalize("NFD", f["title"]).lower()))


def assemble(folder, meta):
    """The settings and the script of a tweak, with its backgrounds and palettes put in place."""
    script, prefs = (folder / "tweak.js").read_text(encoding="utf-8"), meta.get("prefs", [])
    if (folder / "backgrounds").is_dir():
        palettes = load(folder / "palettes.json")
        chosen = next((r for r in prefs if r.get("options") == "backgrounds"), None) or die(f"{folder.name}: no list of backgrounds in package.json")
        backgrounds = read_backgrounds(folder, chosen["default"])
        lists = {"backgrounds": [f["title"] for f in backgrounds], "palettes": [OWN, *palettes, CUSTOM]}
        prefs = [{**r, "options": lists[r["options"]]} if isinstance(r.get("options"), str) else r for r in prefs]
        for mark, value in (("__BACKGROUNDS__", backgrounds), ("__PALETTES__", palettes)):
            script = script.replace(mark, json.dumps(value, ensure_ascii=False))
        if len(script.encode("utf-8")) > LIMIT:
            die(f"{folder.name}: the script is larger than {LIMIT} bytes")
    return prefs, script


def read_tweaks():
    tweaks, ids = [], set()
    for folder in sorted(p for p in (ROOT / "tweaks").iterdir() if p.is_dir()):
        name = folder.name
        meta = load(folder / "package.json")
        for key in ("id", "name", "version"):
            if not isinstance(meta.get(key), str) or not meta[key]:
                die(f'{name}: "{key}" is missing in package.json')
        if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,99}", meta["id"]):
            die(f'{name}: "id" takes letters, digits, ".", "-", "_"')
        if meta["id"] in ids:
            die(f'{name}: the id {meta["id"]} is used twice')
        if meta.get("only") not in (None, "duo", "bar"):
            die(f'{name}: "only" is "duo" or "bar"')
        for row in meta.get("prefs", []):
            if row.get("kind") not in KINDS:
                die(f'{name}: "kind" must be one of {sorted(KINDS)}')
            if row["kind"] != "note" and not row.get("key"):
                die(f'{name}: a setting without "key"')
        if not (folder / "tweak.js").is_file():
            die(f"{name}: tweak.js is missing")
        ids.add(meta["id"])
        tweaks.append((folder, meta, *assemble(folder, meta)))
    return tweaks


def main():
    source = load(ROOT / "source.json")
    tweaks = read_tweaks()  # everything is checked before docs/ is touched

    for sub in ("packages", "icons"):
        shutil.rmtree(OUT / sub, ignore_errors=True)
        (OUT / sub).mkdir(parents=True)

    repo = {"name": source["name"], "description": source.get("description", ""), "packages": []}
    if (ROOT / "icon.png").is_file():
        shutil.copyfile(ROOT / "icon.png", OUT / "icon.png")
        repo["icon"] = "icon.png"

    for folder, meta, prefs, script in tweaks:
        body = {k: meta[k] for k in INDEX if k in meta}
        body["prefs"] = prefs
        body["script"] = script
        data = dump(body)
        path = f'packages/{meta["id"]}-{meta["version"]}.json'
        (OUT / path).write_bytes(data)
        entry = {k: meta[k] for k in INDEX if k in meta}
        entry["file"] = path
        entry["sha256"] = hashlib.sha256(data).hexdigest()
        if (folder / "icon.png").is_file():
            entry["icon"] = f'icons/{meta["id"]}.png'
            shutil.copyfile(folder / "icon.png", OUT / entry["icon"])
        repo["packages"].append(entry)

    (OUT / "repo.json").write_bytes(dump(repo))
    print(f"docs/repo.json: {len(tweaks)} tweak(s)")


if __name__ == "__main__":
    main()
