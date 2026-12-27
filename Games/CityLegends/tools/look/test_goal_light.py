"""test_goal_light.py (26 Dec 2026): client/GoalLight without Studio, with fake Beams. It can't see anything: how it looks is for a picture.
  python tools/look/test_goal_light.py          (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
UI = os.path.join(ROOT, "tools", "ui_pack")
sys.dont_write_bytecode = True
sys.path.insert(0, UI)
import luau

mods = own_tmp()
for path in (ROOT + "/src/shared/HolyPlaces.lua", ROOT + "/src/client/GoalLight.lua"):
    name = os.path.basename(path)[:-4]
    text = open(path, encoding="utf-8").read()
    open(os.path.join(mods, name + ".lua"), "w", encoding="utf-8").write(luau.convert(text, name)[0])
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
bad = subprocess.call([lua, os.path.join(HERE, "test_goal_light.lua"), mods, os.path.join(UI, "roblox.lua")])
shutil.rmtree(mods, ignore_errors=True)
sys.exit(1 if bad else 0)
