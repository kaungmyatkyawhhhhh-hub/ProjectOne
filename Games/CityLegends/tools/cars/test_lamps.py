"""test_lamps.py (28 Dec 2026): what do every car's lamps look like by day, with the lights off and with them on? Without Studio.
Runs the game's own CarLamps, LampLife and CarFinish (test_lamps.lua) on all cars of build/repair/parts:
  head: by day with the engine on only the cars of DAY_STRIP glow (a whole lamp glowing by day is a flat white plate), low and high
        beam light every car, off is off; the clear lens over a lamp is clear, not a black film
  tail: by day every car shows red at the back, by one of the rules, or stands below with its reason; and something is there to light red
It can't see whether a colour looks right in the game.
  python tools/cars/test_lamps.py [folder with other CarLamps.lua / LampLife.lua / CarFinish.lua]    (needs lua 5.4, or LUA=path)"""
import atexit, glob, json, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.join(ROOT, "tools", "ui_pack"))
import luau
# no red lens and no rule by day, and why that is right (the real car or the picture of the lamp was looked at)
PICTURE = "bentz_sls lambrini_lp560 lambrini_lp570 lambrini_lp640 lambrini_svj nisun_r34 pleiad_gc8 ronin_cp9a_champ toyoka_ae86".split()  # red is drawn in the lamp's own picture
CLEAR = {"astin_dbx": "smoked strip", "bugotti_veyron_sport": "clear lamps", "mclaran_12c": "clear strips"}
other = sys.argv[1] if len(sys.argv) > 1 else None
def read(d, n):
    p = os.path.join(other, n + ".lua") if other and os.path.exists(os.path.join(other, n + ".lua")) else os.path.join(ROOT, "src", d, n + ".lua")
    return open(p, encoding="utf-8").read().replace("\r\n", "\n")
tmp = tempfile.mkdtemp(); atexit.register(shutil.rmtree, tmp, True)
def put(name, text): open(os.path.join(tmp, name + ".lua"), "w", encoding="utf-8").write(text)
for d, n in (("shared", "Config"), ("shared", "Cars"), ("shared", "CarMeta"), ("client", "CarFinish"), ("client", "CarLamps"), ("client", "LampLife")): put(n, luau.convert(read(d, n), n)[0])
q = json.dumps; out, bad = [], []
for f in sorted(glob.glob(os.path.join(ROOT, "build/repair/parts/*.txt"))):
    rows = [l.split("|") for l in open(f, encoding="utf-8").read().splitlines()[2:]]
    parts = ",".join("{name=%s,door=%s,colour={%s},alpha=%s}" % (q(p[0]), q(p[1]), p[4], p[5] or 0) for p in rows if len(p) > 10)
    id = os.path.basename(f)[:-4]; out.append("[%s]={why=%s,parts={%s}}" % (q(id), q("picture" if id in PICTURE else CLEAR.get(id, "")), parts))
    # no lamp shell of its own (the Bugattis): TailLights must name a part the car has, or it never lights red
    if not any(p[0].startswith("LampFx_Tail") for p in rows):
        row = re.search(r"\t%s = \{\s*shells = \{(.*?)\},\s*spots" % id, read("client", "TailLights"), re.S)
        names = re.findall(r'name = "([^"]+)"', row.group(1)) if row else []
        if not names or any(n not in [p[0] for p in rows] for n in names): bad.append(id)
assert len(out) >= 58, "only %d parts files" % len(out)
put("list", "return {" + ",\n".join(out) + "}")
exe = os.environ.get("LUA") or shutil.which("lua") or shutil.which("lua5.4") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
assert exe, "no lua 5.4"
for id in bad: print("FAIL  %s: nothing lights red at the back (no LampFx_Tail, and TailLights names no part of it)" % id)
sys.exit(subprocess.run([exe, os.path.join(HERE, "test_lamps.lua"), tmp]).returncode or bool(bad))
