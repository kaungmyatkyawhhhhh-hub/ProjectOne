"""flames_test.py (28 Dec 2026): does a flame come out of every car's exhaust, and where? Without Studio.
  python tools/cars/flames_test.py              every car: YES / NO, why, the revs, the pipes against the car's box and its surface
  python tools/cars/flames_test.py drive        only the driving (30 s), no geometry
  python tools/cars/flames_test.py drive <folder>   the same with the older Step.lua, init.lua, FlameRule.lua in that folder"""
import concurrent.futures, os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(ROOT, "tools", x) for x in ("perf", "exhaust", "ui_pack", "cars")]
import luau, test_steering as ts


def drive(old=None):
    mods = ts.build(old)
    s = open(os.path.join(ROOT, "src/shared/ExhaustTips.lua"), encoding="utf-8").read().replace("require(script.Parent.Cars)", 'require("Cars")').replace("require(script.Parent.FlameRule)", 'require("FlameRule")')
    open(mods + "/ExhaustTips.lua", "w", encoding="utf-8").write(luau.convert(s, "ExhaustTips")[0])
    h = open(os.path.join(ROOT, "tools/perf/test_steering.lua"), encoding="utf-8").read()
    h = h[:h.index("local M = {}")]
    def sub(a, b):
        nonlocal h
        assert h.count(a) == 1, a
        h = h.replace(a, b)
    sub("FlameRule = FlameRule, HARD_SURFACE", "flameShot = function(st, n, z) if n and n > 0 then SHOTS[#SHOTS + 1] = { t = CLOCK, n = n, size = z, kind = KIND } end end, FlameRule = FlameRule, HARD_SURFACE")
    sub('return k == "CarId" and id or nil', 'return k == "CarId" and id or k == "Parts" and PARTS and CarStats.encodeParts(PARTS) or nil')
    # which of the three asked
    h += '\nfor _, k in ipairs({ "lift", "shift", "launch" }) do local f = FlameRule[k] FlameRule[k] = function(a, b, ...) KIND = k if k == "lift" then LIFTRPM = b end return f(a, b, ...) end end\nSHOTS, CLOCK = {}, 0\n'
    lst = h + '\nfor id in pairs(Cars.ById) do print(id) end'
    test = open(HERE + "/flames_test.lua", encoding="utf-8").read()
    def go(text, n):
        f = "%s/run_%s.lua" % (mods, n); open(f, "w", encoding="utf-8").write(text)
        return subprocess.run([ts.lua, f, mods, os.path.join(ts.UI, "roblox.lua"), "", ""], capture_output=True, text=True, encoding="utf-8")
    r = go(lst, "ids"); ids = sorted(r.stdout.split())
    if not ids: sys.exit(r.stderr)
    n = os.cpu_count() or 4; parts = [ids[i::n] for i in range(n)]
    with concurrent.futures.ThreadPoolExecutor(n) as ex:
        res = list(ex.map(lambda k: go(h + "\nIDS = {" + ",".join('"%s"' % i for i in parts[k]) + "}\n" + test, k), range(n)))
    out = {}
    for r in res:
        if r.returncode: sys.exit(r.stderr[-900:])
        for l in r.stdout.splitlines():
            a, _, b = l.partition(" | "); out[a] = dict(x.split("=", 1) for x in b.split())
    return out


def pipes(cid):
    """each pipe of a car against its model: how far its mouth is from the nearest metal (cm), whether anything covers it from behind (or from the side), inside the box, the box with the doors left out"""
    import numpy as np, tips_offline as t
    T, col, W, N, lo, hi, L = t.frame(cid); mid = (lo[0]+hi[0])/2; out, bad = [], []
    for k, r in enumerate(t.rows_of(ROOT+"/src/shared/ExhaustTips.lua")[cid]):
        side = r[3] if len(r) > 3 else 0; p = np.array([mid+r[0]*L, lo[1]+r[1]*L, hi[2]-r[2]*L])
        x, y, z = (-side*p[2], p[1], side*p[0]) if side else p
        im, s, Z = t.picture(T, col, x-.45, x+.45, y-.45, y+.45, 300, z, side)
        ring = Z[60:240, 60:240]; yy, xx = np.mgrid[-90:90, -90:90]; d = np.hypot(xx, yy)/s/3*100  # cm from the middle
        cover = (Z[145:156, 145:156].mean()-z)/3*100; near = np.abs(ring[d < 8]-z).min()/3*100
        w = []
        if cover > 3: w.append("%.0f cm of car in front of it" % cover)
        if near > 4: w.append("%.0f cm from any metal" % near)
        if not (lo-.02 <= p).all() or not (p <= hi+.02).all(): w.append("outside the car's box")
        out.append("(%+.2f, %.2f, %+.2f m)" % tuple((p-[mid, lo[1], hi[2]])/3)); bad += ["pipe %d: %s" % (k+1, q) for q in w]
    return out, bad


if __name__ == "__main__":
    D = drive(next((a for a in sys.argv[1:] if os.path.isdir(a)), None)); no = 0; geo = {}
    show = lambda c: not c.endswith(("_sport", "_top")) or D[c]["row"] == "own"
    if "drive" not in sys.argv:
        import tips_offline as t
        have = set(t.rows_of(ROOT + "/src/shared/ExhaustTips.lua"))
        with concurrent.futures.ProcessPoolExecutor(6) as ex:
            todo = sorted(have); geo = dict(zip(todo, ex.map(pipes, todo)))
    print("YES = a flame in town (ten pulls to 50-90 mph from cold), on a lift-off in each of its gears, on a change up, with a decat pipe alone, with a swapped engine, never on a stock car, and every pipe mouth open and on the car")
    for c, d in sorted(D.items()):
        if d["sold"] != "true": continue
        why = []
        if d["fits"] != "true": why.append("no real flame tune exists for it (FlameRule can = false)")
        elif d["electric"] == "true": why.append("electric")
        else:
            if d["tips"] == "0": why.append("no pipe row in ExhaustTips")
            if d["town"] == "0": why.append("never in town")
            a, b = map(int, d["gears"].split("-"))
            if int(d["lifts"]) < b - a + 1: why.append("lift-off in gears %s: only %s light (%s)" % (d["gears"], d["lifts"], d["liftRevs"]))
            if d["pullFlames"] == "0" and d["shift"] != "0": why.append("no flame on a change up")
            if d["decat"] == "true" and d["decatLift"] == "0": why.append("a decat pipe never lights")
            if d.get("swap") == "0": why.append("a swapped engine never lights")
            if d["stock"] != "0": why.append("a STOCK car lights")
        tips, bad = geo.get(d["model"], ([], []))
        why += bad
        if d["fits"] == "true": no += bool(why)
        if show(c) or why and d["fits"] == "true":
            print("%-4s%-26s %s | town %s (first on pull %s) | changes up %s | hot after %s s | pipes %s" % ("NO" if why else "YES", c, "; ".join(why) or "ok", d.get("town"), d.get("townTries"), d.get("pullFlames"), d.get("hotAt"), " ".join(tips)))
    print("ALL GOOD" if not no else "%d cars that should and don't" % no); sys.exit(1 if no else 0)
