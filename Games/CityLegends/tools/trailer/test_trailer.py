"""test_trailer.py: the film player without Studio: compiles both texts, plays the 14 shots on a fake clock (test_trailer.lua), measures what
came out and draws top_view.png and poses.png.   python tools/trailer/test_trailer.py   (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, json, os, re, shutil, subprocess, sys, tempfile
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(ROOT, "tools", "ui_pack")]
import luau
import make_trailer

bad = 0


def check(ok, what):
    global bad
    bad += not ok
    print(("ok    " if ok else "FAIL  ") + what)


def read(path):
    return open(path, encoding="utf-8").read()


tmp = own_tmp()
make_trailer.main()
for name in ("film_client", "stage_server"):
    text = read(f"{HERE}/{name}.luau")
    out, p = luau.convert(text, name)
    open(f"{tmp}/{name}.lua", "w", encoding="utf-8").write(out)
    check(not p.warns and not p.unknown, f"{name}.luau compiles, {len(text)} characters, {p.main} locals (limit 200)")
    r = subprocess.run([sys.executable, f"{ROOT}/tools/undeclared.py", f"{HERE}/{name}.src.luau"], capture_output=True, text=True).stdout
    check(r.strip().endswith("undeclared names: 0"), f"{name}: every name is declared")
open(f"{tmp}/DriverBody.lua", "w", encoding="utf-8").write(luau.convert(read(f"{ROOT}/src/client/DriverBody.lua"), "DriverBody")[0])
D = make_trailer.data()
for name in ("JailData", "PrisonData"):  # (the game's own numbers: the frame, the cable, the lamps)
    open(f"{tmp}/{name}.lua", "w", encoding="utf-8").write(luau.convert(read(f"{ROOT}/src/shared/{name}.lua"), name)[0])
ground = [k[1:4] for s in D["shots"] for part in ("cars", "props", "people") for c in s[part] for k in c["path"]]
off, info = (json.loads(read(f"{ROOT}/tools/prison_kit/{n}.json")) for n in ("off", "PrisonBits.info"))
kit = {n: [a - b for a, b in zip(info[n]["centre"], off[n])] for n in ("CellDoor", "CableHandle", "LampHead", "LampGlass")}
open(f"{tmp}/plan.lua", "w").write("return " + make_trailer.lua({"ground": ground, "kit": kit}))
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
for how in ("", "bare", "high"):
    r = subprocess.run([lua, f"{HERE}/test_trailer.lua", tmp, f"{ROOT}/tools/ui_pack/roblox.lua", f"{tmp}/run{how}.txt", how], capture_output=True, text=True, encoding="utf-8", errors="replace")
    print(r.stdout.rstrip() + ("\n" + r.stderr[-1500:] if r.stderr else ""))
    check(r.returncode == 0, {"": "the whole film", "bare": "an old version of the game (things missing)", "high": "a road 0.3 studs higher"}[how] + " on the fake clock")

rows = defaultdict(list)
for line in read(f"{tmp}/run.txt").splitlines():
    k, *v = line.split(" ")
    rows[k].append([float(x) if re.fullmatch(r"-?[\d.]+(e-?\d+)?", x) else x for x in v])
sys.path.insert(0, HERE)
import judge_trailer
bad += judge_trailer.main(rows, D, HERE)
shutil.rmtree(tmp, ignore_errors=True)
print("ALL GOOD" if not bad else f"{bad} THINGS ARE WRONG")
sys.exit(1 if bad else 0)
