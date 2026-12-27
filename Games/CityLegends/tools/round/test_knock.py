"""test_knock.py: cars knock over lamps, poles, signs and trees (client/Knock) without Studio: compiles every file it touches, then drives
real cars' outlines through kit pieces on a fake clock (test_knock.lua). It can't see or hear: look at it in a Play.
python tools/round/test_knock.py   (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, json, os, re, shutil, subprocess, sys, tempfile, time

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


for name in "shared/KnockData client/Knock client/LampPools client/LivingMap client/LivingWind client/YangonMedians shared/Config shared/SoundBank".split():
    path = f"{ROOT}/src/{name}.lua"
    p = luau.convert(read(path), name)[1]
    new = "Knock" in name  # (the other files have lines of other people)
    r = subprocess.run([sys.executable, f"{ROOT}/tools/undeclared.py", path], capture_output=True, text=True).stdout.strip() if new else "undeclared names: 0"
    check(not p.warns and not p.unknown and p.main < 200 and r.endswith("undeclared names: 0"), f"{name} compiles")
    if new:
        code = re.sub(r"--\[\[.*?\]\]", "", read(path), flags=re.S)
        check(not re.search(r"^\s*\(", code, re.M), f"{name}: no line starts with (")

# the sounds: every one the code asks for is in the bank, measured, several takes, with a pause between two
events, measured = json.loads(read(f"{ROOT}/tools/sound/bank_events.json")), json.loads(read(f"{ROOT}/tools/sound/measured.json"))
bank = read(f"{ROOT}/src/shared/SoundBank.lua")
for key in sorted(set(re.findall(r'"(Knock\w+)"', read(f"{ROOT}/src/shared/KnockData.lua")))):
    e = events.get(key)
    takes = [[str(i if isinstance(i, int) else i[0]) for i in l["ids"]] for l in e["layers"]] if e else [[]]
    check(e and len(takes[0]) >= 3 and all(i in measured and i in bank for t in takes for i in t) and e.get("gap", 0) >= 0.2 and e.get("max") == 2 and f"\t{key} = {{" in bank,
          f"sound {key}: {' + '.join(str(len(t)) for t in takes)} takes, measured, at most one per {e.get('gap') if e else '?'} s")

lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
if not lua:
    sys.exit("no lua 5.4 found: set LUA=path")
tmp = own_tmp()
# real CFrame math: the block of tools/trailer/test_trailer.lua
t = read(f"{ROOT}/tools/trailer/test_trailer.lua")
a = t.index("local V = Vector3.new\n")
open(f"{tmp}/cframe.txt", "w", encoding="utf-8").write(t[a:t.index("\n---", a)])
for f in glob.glob(f"{ROOT}/src/shared/*.lua") + [f"{ROOT}/src/client/Knock.lua"]:
    n = os.path.basename(f)[:-4]
    if os.path.getsize(f) < 200000:
        try:
            open(f"{tmp}/{n}.lua", "w", encoding="utf-8").write(luau.convert(read(f), n)[0])
        except Exception as e:  # (somebody is in the middle of editing it: only a problem if the test needs it)
            print("skipped", n, e)
r = subprocess.run([lua, f"{HERE}/test_knock.lua", tmp, f"{UI}/roblox.lua", "knock", f"{ROOT}/tools/market/money_holes/common.lua", f"{tmp}/cframe.txt"], capture_output=True, text=True, encoding="utf-8", errors="replace")
print(r.stdout.rstrip() + ("\n" + r.stderr[-2500:] if r.stderr else ""))
check(r.returncode == 0, "the drives")
shutil.rmtree(tmp, ignore_errors=True)
print("%s, %.1f s" % ("ALL PASS" if not bad else f"{bad} FAILED", time.time() - t0))
sys.exit(1 if bad else 0)
