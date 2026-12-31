"""test_guns.py: the guns without Studio. Compiles every file they touch, plays the player's side on a phone and a PC (test_client.lua),
then the server's side (tools/market/money_holes: t5 arrests, t11 robberies and guns, t12 the ladder and the police's tools, t13 the store and the bag, t14 only the handcuffs). About 20 s.
python tools/guns/test_guns.py   (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(ROOT, "tools", "ui_pack"))
sys.stdout.reconfigure(encoding="utf-8")
import luau

t0, bad = time.time(), 0
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
FILES = "server/Guns server/Crime client/GunsClient client/GunShop client/ToolFx client/Sprint shared/GunData shared/ConfigSounds shared/StringsMore".split()
tmp = own_tmp()
for f in FILES:
    text = open(f"{ROOT}/src/{f}.lua", encoding="utf-8").read()
    out, p = luau.convert(text, f)
    open(f"{tmp}/one.lua", "w", encoding="utf-8").write(out)
    r = subprocess.run([lua, "-e", f"assert(loadfile([[{tmp}/one.lua]]))"], capture_output=True, text=True)
    starts = [l.strip() for l in re.sub(r"--\[\[.*?\]\]", "", text, flags=re.S).splitlines() if l.strip().startswith("(")]
    wrong = r.returncode or p.warns or p.unknown or p.main > 200 or len(text) >= 200000 or (starts and f != "shared/StringsMore")
    bad += bool(wrong)
    if wrong:
        print("FAIL ", f, r.stderr[-300:], p.warns, p.unknown, p.main, starts)
sounds = open(f"{ROOT}/src/shared/ConfigSounds.lua", encoding="utf-8").read()
data = open(f"{ROOT}/src/shared/GunData.lua", encoding="utf-8").read()
used = set(re.findall(r'(?:shot|load) = "(\w+)"', data)) | {k for f in ("GunsClient", "GunShop", "ToolFx") for k in re.findall(r'Audio\.play\((?:if [^"]*"\w+" then )?"(\w+)"', open(f"{ROOT}/src/client/{f}.lua", encoding="utf-8").read())}
missing = [k for k in sorted(used) if k != "tick" and not re.search(rf"^\s*{k} = ", sounds, re.M)]
bad += bool(missing)
print("compiled", len(FILES), "files,", len(used), "sounds used, not in ConfigSounds:", missing or "none")

for d in ("shared", "client", "client/Driving"):
    for f in glob.glob(f"{ROOT}/src/{d}/*.lua"):
        n = os.path.basename(f)[:-4]
        if "." not in n and "Lanes1to1" not in n and "StreetLife" not in n and os.path.getsize(f) <= 260000:
            try:
                open(f"{tmp}/{n}.lua", "w", encoding="utf-8").write(luau.convert(open(f, encoding="utf-8").read(), n)[0])
            except Exception as e:  # (somebody is in the middle of editing it: only a problem if the test needs it)
                print("skipped", n, e)
for phone in ("1", "0"):
    bad += subprocess.call([lua, f"{HERE}/test_client.lua", tmp, f"{ROOT}/tools/ui_pack/roblox.lua"], env=dict(os.environ, PHONE=phone)) != 0
shutil.rmtree(tmp, ignore_errors=True)
for t in ("t5_arrests", "t11_robberies", "t12_ladder", "t13_store", "t14_cuffs") if "client" not in sys.argv else ():
    r = subprocess.run([sys.executable, f"{ROOT}/tools/market/money_holes/run.py", t], capture_output=True, text=True, encoding="utf-8", errors="replace")
    lines = r.stdout.splitlines()
    print(t, "ok" if r.returncode == 0 else "FAILED", sum(l.startswith("  ok") for l in lines), "checks")
    print("\n".join(l for l in lines if "FAIL" in l) or "", end="" if r.returncode == 0 else r.stderr[-600:] + "\n")
    bad += r.returncode != 0
print(("ALL GOOD" if not bad else f"{bad} THINGS ARE WRONG") + f" ({time.time() - t0:.0f} s)")
sys.exit(1 if bad else 0)
