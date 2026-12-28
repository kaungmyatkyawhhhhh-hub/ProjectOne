"""test_living.py (26 Dec 2026): LivingMap and its ten items without Studio: a fake street that streams in and out, 5 minutes of
driving, walking, rain, night, menus, respawn, another car and a jump at 60 frames a second, on a good and on a weak phone.
Checks the limits every frame, that the birds, leaves and drops stay out of the way, and that everything is back in its place at the end.
It can't see or hear anything, and it does not know Roblox's own times: LivingMap.stats() in Studio does.
  python tools/living/test_living.py          (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, json, os, re, shutil, struct, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
UI = os.path.join(ROOT, "tools", "ui_pack")
sys.dont_write_bytecode = True
sys.path.insert(0, UI)
import luau

mods = own_tmp()
SRC = os.environ.get("LIVING_SRC") or os.path.join(ROOT, "src", "client")  # (another folder: does the test fail on an old version?)
for path in [(SRC if n.startswith("Living") else "src/client") + "/%s.lua" % n for n in "LivingMap LivingNight LivingRattle LivingLeaves LivingCrows LivingWind LivingPuddles LivingWake LivingMoths LivingAlarm LivingDrops SoundPlay Frame".split()] + ["src/shared/SoundBank.lua"]:
    name = os.path.basename(path)[:-4]
    open(os.path.join(mods, name + ".lua"), "w", encoding="utf-8").write(luau.convert(open(os.path.join(ROOT, path), encoding="utf-8").read(), name)[0])

# the same once more with short mesh ids, so that the birds and the leaves always run in the test (the real ids are in since 27 Dec)
text = open(os.path.join(SRC, "LivingMap.lua"), encoding="utf-8").read()
full, n = re.subn(r'\b(crowBody|crowWing|leaf) = "(?:rbxassetid://)?\d*"', lambda m: m[1] + ' = "1"', text)
assert n == 3, "MESH looks different now"
open(os.path.join(mods, "LivingMapFull.lua"), "w", encoding="utf-8").write(luau.convert(full, "LivingMap")[0])
# ... and once without any: what needs them must stay off
bare = full.replace('crowBody = "1"', 'crowBody = ""').replace('crowWing = "1"', 'crowWing = ""').replace('leaf = "1"', 'leaf = ""')
open(os.path.join(mods, "LivingMap.lua"), "w", encoding="utf-8").write(luau.convert(bare, "LivingMap")[0])

# how long the recordings are and where in them the sound is; how big the mesh files are
heard = json.load(open(os.path.join(ROOT, "tools", "sound", "measured.json"), encoding="utf-8"))
out = ["return { heard = {"] + ["[%s] = { %s, %s, %s }," % (k, v["sec"], v["starts"], v["ends"]) for k, v in heard.items() if k.isdigit() and "ends" in v] + ["}, size = {"]
for key, file in dict(crowBody="crow_body", crowWing="crow_wing", leaf="street_leaf").items():
    path = os.path.join(ROOT, "imports", "sync", file + ".glb")
    if os.path.exists(path):
        b = open(path, "rb").read()
        j = json.loads(b[20:20 + struct.unpack_from("<I", b, 12)[0]])
        a = j["accessors"][j["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]
        out.append("%s = { %s }," % (key, ", ".join("%.4f" % (h - l) for l, h in zip(a["min"], a["max"]))))
open(os.path.join(mods, "Facts.lua"), "w").write("\n".join(out + ["} }"]))

lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
bad = 0
runs = [subprocess.Popen([lua, os.path.join(HERE, "test_living.lua"), mods, os.path.join(UI, "roblox.lua"), how], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        for how in ("good", "weak", "slow", "empty")] # (side by side: 8 s, not 25)
for r in runs:
    print(r.communicate()[0].decode("utf-8", "replace").replace("\r\n", "\n"), end="")
    bad += r.returncode != 0
shutil.rmtree(mods, ignore_errors=True)
print("ALL PASS" if not bad else "FAILED: %d of 4 runs" % bad)
sys.exit(1 if bad else 0)
