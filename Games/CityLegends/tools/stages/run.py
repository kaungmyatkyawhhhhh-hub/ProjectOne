"""run.py: tests the UPGRADE screen's stages (CarStats.stage, server CarLevels "stage" and "sellAll") without Studio, on the
game's own files, for every car on sale, and prints what the stages cost.
Usage: python tools/stages/run.py [car ids for the price table]      (needs lua 5.4 on the PATH, or LUA=path)"""
import glob, os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.join(HERE, "..", "ui_pack")
sys.path.insert(0, UI)
import luau

SRC = os.path.join(HERE, "..", "..", "src")
mods = tempfile.mkdtemp()
for f in glob.glob(SRC + "/shared/*.lua") + [SRC + "/server/CarLevels.lua"]:
    if os.path.getsize(f) < 260000:
        n = os.path.basename(f)[:-4]
        open(os.path.join(mods, n + ".lua"), "w", encoding="utf-8").write(luau.convert(open(f, encoding="utf-8").read(), n)[0])
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
sys.exit(subprocess.call([lua, os.path.join(HERE, "test.lua"), mods, os.path.join(UI, "roblox.lua"), ",".join(sys.argv[1:])]))
