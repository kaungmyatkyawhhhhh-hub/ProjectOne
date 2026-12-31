"""test_store.py: tools/guns/GunStore.luau without Studio: the parts' shapes (nothing overlaps, no two faces in one plane, not over 150), then go, check,
a second go, something in the way, undo, in a small made-up Studio. python tools/guns/test_store.py   (lua 5.4 on the PATH, or LUA=path)"""
import atexit, glob, os, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, "..", "ui_pack"))
import luau
tmp = tempfile.mkdtemp(); atexit.register(shutil.rmtree, tmp, True)
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
open(tmp + "/store.lua", "w", encoding="utf-8").write(luau.convert(open(HERE + "/GunStore.luau", encoding="utf-8").read(), "GunStore")[0])
sys.exit(subprocess.call([lua, HERE + "/test_store.lua", tmp + "/store.lua", HERE + "/../ui_pack/roblox.lua"]))
