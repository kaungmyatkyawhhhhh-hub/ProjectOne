"""money_holes/run.py: the cheats that made money for free (24 Dec 2026), each tried on the game's own server modules
under plain Lua 5.4 (converted by tools/ui_pack/luau.py), and next to each an honest player who must be paid as always.
  python tools/market/money_holes/run.py                 all tests on src/server
  python tools/market/money_holes/run.py t5_arrests      one test
  python tools/market/money_holes/run.py --server DIR    with DIR's copies of server modules first (an older version):
                                                         its "cheat" lines should FAIL, its "honest" lines pass
Needs lua 5.4: on the PATH, or LUA=path."""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
UI = os.path.join(ROOT, "tools", "ui_pack")
sys.dont_write_bytecode = True
sys.path.insert(0, UI)
import luau

args = sys.argv[1:]
old = None
if "--server" in args:
    i = args.index("--server")
    old = args[i + 1]
    del args[i:i + 2]

lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
if not lua:
    sys.exit("no lua 5.4 found: set LUA=path")

t0 = time.time()
mods = own_tmp()


def put(name, text):
    open(os.path.join(mods, name + ".lua"), "w", encoding="utf-8").write(luau.convert(text, name)[0])


def server(name):
    path = os.path.join(old, name) if old else ""
    return open(path if os.path.exists(path) else os.path.join(ROOT, "src", "server", name), encoding="utf-8").read()


NEED = ("Activities", "Challenges", "Crime", "CarLevels", "PlayerData", "Store", "Shop", "Rewards")
for f in glob.glob(ROOT + "/src/shared/*.lua") + glob.glob(ROOT + "/src/server/*.lua"):
    name = os.path.basename(f)[:-4]
    if name.endswith(".server") or "Lanes1to1" in name or "StreetLife" in name or os.path.getsize(f) > 200000:
        continue
    text = server(name + ".lua") if os.path.basename(os.path.dirname(f)) == "server" else open(f, encoding="utf-8").read()
    if name == "ActivityData":
        text = text.replace("local seed = 7\n", "local seed = 7.0\n")  # (Luau's numbers are all floats: with Lua's integers the chips' dice go round for ever)
    try:
        put(name, text)
    except Exception as e:  # (a module somebody is in the middle of editing: only a problem if a test needs it)
        if name in NEED:
            raise
        print("skipped", name, e)
# the cut-up handler alone, out of the main script (its other locals are the test's)
main = server("Main.server.lua")
a = main.index("local E = Config.Economy\nlocal CUT_MINUTE")
put("CutUps", main[a:main.index("\n-- Passive driving income", a)])

bad = 0
for t in sorted(glob.glob(HERE + "/t*.lua")):
    name = os.path.basename(t)[:-4]
    if args and name not in args:
        continue
    print("== " + name, flush=True)
    bad += subprocess.call([lua, t, mods, os.path.join(UI, "roblox.lua")]) != 0
shutil.rmtree(mods, ignore_errors=True)
print("%s, %.1f s" % ("ALL PASS" if not bad else "%d test files FAILED" % bad, time.time() - t0))
sys.exit(1 if bad else 0)
