"""test_steering.py: how the car steers and launches, without Studio: the real Driving step, input and tyre model in plain Lua 5.4.
and how it lies on slopes, crests, kerbs, studs, road joints and jumps (test_slopes.lua).
  python tools/perf/test_steering.py              PASS / FAIL on every point (its parts run at once, about 15 s)
  python tools/perf/test_steering.py <folder>     the same slopes with the older Step.lua, init.lua, ConfigFeel.lua, CarPhysics.lua in that folder"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import concurrent.futures, glob, os, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
UI = os.path.join(ROOT, "tools", "ui_pack")
sys.dont_write_bytecode = True
sys.path.insert(0, UI)
import luau

lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
if not lua:
    sys.exit("no lua 5.4 found: set LUA=path")


def build(old=None):
    """the modules as plain Lua in a new folder; old = a folder with older Step / init / ConfigFeel / CarPhysics files"""
    mods = own_tmp()

    def src(path):
        o = os.path.join(old, os.path.basename(path)) if old else ""
        return open(o if os.path.exists(o) else os.path.join(ROOT, "src", path), encoding="utf-8").read()

    def put(name, text):
        open(os.path.join(mods, name + ".lua"), "w", encoding="utf-8").write(luau.convert(text, name)[0])

    for n in "Config ConfigFeel ConfigSounds Credits Cars CarMeta CarStats PartData CarBuilder CarPhysics CarPhysicsData CrimeData ExhaustRB26 FlameRule HopData".split():
        put(n, src("shared/" + n + ".lua"))
    put("Step", src("client/Driving/Step.lua"))
    put("TyreSound", src("client/TyreSound.lua"))
    init = src("client/Driving/init.lua")
    a = init.index("local function readInput()")
    put("ReadInput", init[a:init.index("\n-- nitro: Left Ctrl", a)].replace("local function readInput", "function readInput", 1))
    a = init.index("\tlocal function applyTune()")
    put("Tune", init[a:init.index("\n\tend\n", a) + 6].replace("local function applyTune", "function applyTune", 1))
    return mods


def part(mods, script, *more):
    return subprocess.run([lua, os.path.join(HERE, "test_steering.lua"), mods, os.path.join(UI, "roblox.lua"), "", script, *more], capture_output=True, text=True, encoding="utf-8")


def run(script, old=None, *more):
    mods = build(old)
    try:
        return part(mods, script, *more)
    finally:
        shutil.rmtree(mods, ignore_errors=True)


TOUCHED = "client/Driving/Step client/Driving/init client/Driving/Render client/UI shared/ConfigFeel shared/CarPhysics shared/Strings".split()


def grammar(n):
    """a script this work touched is good Luau and loads"""
    try:
        text, p = luau.convert(open(os.path.join(ROOT, "src", n + ".lua"), encoding="utf-8").read(), n)
        r = subprocess.run([lua, "-"], input="local f, e = load([==========[" + text + "]==========]) if not f then error(e) end", capture_output=True, text=True, encoding="utf-8")
        why = [r.stderr.strip()] if r.returncode else [str(w) for w in p.warns] + ["unknown name " + u for u in p.unknown]
    except luau.Err as e:
        why = [str(e)]
    return bool(why), ("FAIL  " if why else "PASS  ") + n + " compiles " + "; ".join(why)


if __name__ == "__main__":
    t0 = time.time()
    old = sys.argv[1] if len(sys.argv) > 1 else None
    steer, slopes = os.path.join(HERE, "test_steering_checks.lua"), os.path.join(HERE, "test_slopes.lua")
    jobs = [(slopes, c + p) for c in "1234" for p in "abc"] + [(slopes, "more")]
    if not old:
        jobs = [(steer, p) for p in "lane4 130,lane2 130,lane3 130,lane1 130,lane4 80,lane2 80,lane3 80,lane1 80,4,2,3,1,smooth1,smooth2,smooth3,smooth4,ways,launch1,launch2,launch3,launch4,launch5,launch6".split(",")] + jobs
    with concurrent.futures.ProcessPoolExecutor() as pool:
        words = [] if old else [pool.submit(grammar, n) for n in TOUCHED]
        mods = build(old)
        try:
            with concurrent.futures.ThreadPoolExecutor(max(4, os.cpu_count() or 4)) as many:
                parts = list(many.map(lambda j: part(mods, *j), jobs))
        finally:
            shutil.rmtree(mods, ignore_errors=True)
        lines = [w.result()[1] for w in words]
    for r, j in zip(parts, jobs):
        lines += r.stdout.splitlines()
        if r.returncode and "FAIL  " not in r.stdout: # (only the end of the story)
            lines.append("FAIL  the part " + j[1] + " stopped: " + r.stderr.split("stack traceback")[0][-300:])
    print("\n".join(lines))
    good, bad = (sum(x.startswith(w) for x in lines) for w in ("PASS", "FAIL"))
    print("\n%s: %d pass, %d fail, %.0f s" % ("SOMETHING FAILS" if bad else "ALL PASS", good, bad, time.time() - t0))
    sys.exit(1 if bad else 0)
