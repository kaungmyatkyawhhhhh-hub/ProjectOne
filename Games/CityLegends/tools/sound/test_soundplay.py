"""test_soundplay.py (26 Dec 2026): the sound engine without Studio: SoundPlay with fake Sounds, and Audio's car part against the version
before it (owner: "do not replace the custom car sounds"). It can't hear anything, and it does not know if an id still loads.
  python tools/sound/test_soundplay.py          (needs lua 5.4 on the PATH, or LUA=path)"""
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

BEFORE = "021023b42f34bb1e2e6cf4ae4fbdabe2ed17bb9f"  # the last Audio.lua before SoundPlay

mods = own_tmp()


def put(name, text):
    open(os.path.join(mods, name + ".lua"), "w", encoding="utf-8").write(luau.convert(text, name)[0])


def read(path):
    return open(os.path.join(ROOT, path), encoding="utf-8").read()


for f in glob.glob(ROOT + "/src/shared/*.lua"):
    if os.path.getsize(f) < 260000:
        try:
            put(os.path.basename(f)[:-4], read(f))
        except Exception as e:  # (somebody is in the middle of editing it; the test says so if it needs it)
            print("skipped", os.path.basename(f), e)
old = subprocess.run(["git", "show", BEFORE + ":./src/client/Audio.lua"], cwd=ROOT, capture_output=True, check=True).stdout.decode("utf-8").replace("\r\n", "\n")
new = read("src/client/Audio.lua")
put("AudioOld", old)
put("Audio", new)
put("SoundPlay", read("src/client/SoundPlay.lua"))
put("TyreSound", read("src/client/TyreSound.lua"))


def engine(text, head):
    a = text.index(head)
    return text[a + len(head):text.index("\n\treturn self :: Engine\nend\n", a)]


# (28 Dec: the owner had the R35, burble, crackle, screech and flames changed, so the code is no longer letter for letter the old one;
# every other car is still compared with it, sound by sound, in the .lua file)
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
bad = subprocess.call([lua, os.path.join(HERE, "test_soundplay.lua"), mods, os.path.join(UI, "roblox.lua")])
shutil.rmtree(mods, ignore_errors=True)
sys.exit(1 if bad else 0)
