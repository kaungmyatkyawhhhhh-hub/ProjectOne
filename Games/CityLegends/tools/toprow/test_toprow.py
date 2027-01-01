"""test_toprow.py (1 Jan 2027): the real plates and lines of the screen's top middle in every combination (client/TopRow), and the pictures over
open robberies (client/RobSigns), on the fake Roblox at three screen sizes: test_toprow.lua.      python tools/toprow/test_toprow.py"""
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
    os.mkdir(t + "/json")
    for w, h, inset, phone in ((812, 375, 58, 1), (1170, 540, 58, 1), (1920, 1080, 58, 0)):
        print(f"{w}x{h}", flush=True)
        r = subprocess.run(["lua", ROOT + "/tools/ui_pack/preview.lua", t, t + "/json", "map", HERE + "/test_toprow.lua"], env={**os.environ, "W": str(w), "H": str(h), "INSET": str(inset), "PHONE": str(phone), "TAG": "test", "GAMELANG": "en"}, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=200)
        print(r.stdout[-3500:], r.stderr[-1500:]); bad += r.returncode != 0
sys.exit(bad)
