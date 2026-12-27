"""test_punch.py: the punch (F on foot) without Studio: compiles every file it touches, then plays the server's rules with the real arrest
code and the client's keys, move, push and button on a fake clock (test_punch.lua).
python tools/round/test_punch.py   (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
UI = os.path.join(ROOT, "tools", "ui_pack")
sys.dont_write_bytecode = True
sys.path[:0] = [UI]
sys.stdout.reconfigure(encoding="utf-8")
import luau

t0, bad = time.time(), 0


def check(ok, what):
    global bad
    bad += not ok
    print(("ok    " if ok else "FAIL  ") + what)


def read(path):
    return open(path, encoding="utf-8").read()


for name in """shared/PunchData server/Punch client/Punch client/OnFoot client/Sprint client/YangonStreetLife client/UI server/Crime
shared/Config shared/ConfigSounds shared/StringsMore""".split():
    path = f"{ROOT}/src/{name}.lua"
    p = luau.convert(read(path), name)[1]
    new = "Punch" in name  # (the other files have lines of other people)
    r = subprocess.run([sys.executable, f"{ROOT}/tools/undeclared.py", path], capture_output=True, text=True).stdout.strip() if new else "undeclared names: 0"
    check(not p.warns and not p.unknown and p.main < 200 and r.endswith("undeclared names: 0"), f"{name} compiles")
    if new:
        check(not re.search(r"^\s*\(", read(path), re.M), f"{name}: no line starts with (")
ids = re.findall(r"^\t\tPunch(\w+) = \{(.*?)\}", read(f"{ROOT}/src/shared/ConfigSounds.lua"), re.M)
check({k: len(set(re.findall(r"rbxassetid://\d+", v))) for k, v in ids} == {"Swing": 3, "Hit": 3, "Metal": 2, "Wood": 2}, "sounds: 3 swings, 3 hits, 2 on metal, 2 on wood")

lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
if not lua:
    sys.exit("no lua 5.4 found: set LUA=path")
tmp = own_tmp()
# real CFrame math: the block of tools/trailer/test_trailer.lua
t = read(f"{ROOT}/tools/trailer/test_trailer.lua")
a = t.index("local V = Vector3.new\n")
open(f"{tmp}/cframe.txt", "w", encoding="utf-8").write(t[a:t.index("\n---", a)])
for side in ("server", "client"):
    os.mkdir(f"{tmp}/{side}")
    for f in glob.glob(f"{ROOT}/src/shared/*.lua") + [f"{ROOT}/src/{side}/{n}.lua" for n in ("Punch", "Crime", "OnFoot", "Sprint")]:
        if os.path.exists(f) and os.path.getsize(f) < 200000:
            n = os.path.basename(f)[:-4]
            try:
                open(f"{tmp}/{side}/{n}.lua", "w", encoding="utf-8").write(luau.convert(read(f), n)[0])
            except Exception as e:  # (somebody is in the middle of editing it: only a problem if the test needs it)
                print("skipped", n, e)
    r = subprocess.run([lua, f"{HERE}/test_punch.lua", f"{tmp}/{side}", f"{UI}/roblox.lua", side, f"{ROOT}/tools/market/money_holes/common.lua", f"{tmp}/cframe.txt"], capture_output=True, text=True, encoding="utf-8", errors="replace")
    print(r.stdout.rstrip() + ("\n" + r.stderr[-2500:] if r.stderr else ""))
    check(r.returncode == 0, f"the {side}'s part")
shutil.rmtree(tmp, ignore_errors=True)
print("%s, %.1f s" % ("ALL PASS" if not bad else f"{bad} FAILED", time.time() - t0))
sys.exit(1 if bad else 0)
