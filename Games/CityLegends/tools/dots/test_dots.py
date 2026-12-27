"""test_dots.py: the players on the maps without Studio: compiles the files, then plays the real server/PlayerDots, client/PlayerDots,
client/Minimap and client/PackKit together on a fake clock (test_dots.lua) and prints the bytes a second.
python tools/dots/test_dots.py   (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(ROOT, "tools", "ui_pack")]
sys.stdout.reconfigure(encoding="utf-8")
import luau

bad = 0
t0 = time.time()


def check(ok, what):
    global bad
    bad += not ok
    print(("ok    " if ok else "FAIL  ") + what)


def read(path):
    return open(path, encoding="utf-8").read()


FILES = "shared/DotData server/PlayerDots client/PlayerDots client/Minimap shared/Config shared/StringsMore".split()
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
tmp = own_tmp()
wrong = []
for f in FILES:
    text = read(f"{ROOT}/src/{f}.lua")
    out, p = luau.convert(text, f)
    open(f"{tmp}/one.lua", "w", encoding="utf-8").write(out)
    r = subprocess.run([lua, "-e", f"assert(loadfile([[{tmp}/one.lua]]))"], capture_output=True, text=True)
    code = [re.sub(r"--.*", "", l).strip() for l in re.sub(r"--\[\[.*?\]\]", "", text, flags=re.S).splitlines()]
    code = [l for l in code if l]
    risky = [b for a, b in zip(code, code[1:]) if b.startswith("(") and not re.search(r"(;|\bthen|\bdo|\belse|\brepeat|[(,{=])$", a)]
    if r.returncode or p.warns or p.unknown or p.main > 200 or len(text.encode()) >= 200000 or risky:
        wrong.append(f"{f}: {r.stderr[-200:]} {p.warns} {p.unknown} {p.main} locals, {len(text)} characters, {risky}")
check(not wrong, f"{len(FILES)} files compile, no line starts with ( {wrong or ''}")
menu = read(f"{ROOT}/src/client/MainMenu.lua")
check('Name = "MapDrawing"' in menu and 'new("UIScale", { Name = "Zoom", Parent = map })' in menu and "pcall(Minimap.drawWhole, map)" in menu, "the menu's map page is still made the way the dots need it")
check("map.Position = UDim2.fromOffset(-cx * scale + paneW / 2, -cz * scale + paneH / 2)" in menu, "...and places its map the same way")

for d in ("shared", "client", "server"):
    os.makedirs(f"{tmp}/{d}")
    for f in glob.glob(f"{ROOT}/src/{d}/*.lua"):
        n = os.path.basename(f)[:-4]
        if "." not in n and (d == "shared" or n in "PlayerDots Minimap PackKit MinimapArt YangonMapArt".split()):
            open(f"{tmp}/{d}/{n}.lua", "w", encoding="utf-8").write(luau.convert(read(f), n)[0])
r = subprocess.run([lua, f"{HERE}/test_dots.lua", tmp, f"{ROOT}/tools/ui_pack/roblox.lua"], capture_output=True, text=True, encoding="utf-8", errors="replace")
print(r.stdout.rstrip()[-4000:] + ("\n" + r.stderr[-2500:] if r.stderr else ""))
check(r.returncode == 0, "test_dots.lua")
shutil.rmtree(tmp, ignore_errors=True)
print(("ALL GOOD" if not bad else f"{bad} THINGS ARE WRONG") + f" ({time.time() - t0:.0f} s)")
sys.exit(1 if bad else 0)
