"""test_map.py (1 Jan 2027): the real map page, round map and route line on the fake Roblox, at three screen sizes: tools/map/test_map.lua.
    python tools/map/test_map.py"""
import glob, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
SRC = os.environ.get("SRC") or ROOT + "/src"  # (SRC=folder: a copy)
sys.path.insert(0, ROOT + "/tools/ui_pack"); import luau
bad = 0
with tempfile.TemporaryDirectory() as t:
    for d in ("shared", "client", "client/Driving"):
        for f in glob.glob(f"{SRC}/{d}/*.lua"):
            n = os.path.basename(f)[:-4]
            if "." not in n: open(f"{t}/{n}.lua", "w", encoding="utf-8").write(luau.convert(open(f, encoding="utf-8").read(), n)[0])
    runs = []  # (all three at once: one after the other takes a minute)
    for w, h, inset, phone in ((812, 375, 58, 1), (1170, 540, 58, 1), (1920, 1080, 58, 0)):
        os.mkdir(f"{t}/json{w}")
        runs.append((w, h, subprocess.Popen(["lua", ROOT + "/tools/ui_pack/preview.lua", t, f"{t}/json{w}", "map", HERE + "/test_map.lua"], env={**os.environ, "W": str(w), "H": str(h), "INSET": str(inset), "PHONE": str(phone), "TAG": "test", "GAMELANG": "en"}, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, encoding="utf-8", errors="replace")))
    for w, h, r in runs:
        out, err = r.communicate(timeout=200); print(f"{w}x{h}", flush=True); print(out[-3500:], err[-1500:]); bad += r.returncode != 0
sys.exit(bad)
