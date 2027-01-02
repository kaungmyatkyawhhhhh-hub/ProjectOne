"""Offline test of the living dials (no Studio): python tools/moves/dials_test.py [car,car]
  python tools/moves/dials_test.py --art <file>   the same with another LamboClusterArt.lua (is Studio's copy good enough?)
Builds every car's instruments with stand-in Roblox objects (the real modules: DialNeedles, OwnDials, DashGauges, EngineSim,
R34Mfd), then drives: starter, 10 s idle, 20 s flat out, 15 s cruising, engine off. Four rounds: with all pictures, with none
of the new ones uploaded, (four cars) changing the units and the car while driving, and "real": the picture ids as they are
in the files now. There every car must have its own drawing (an entry in DashGauges, one in LamboClusterArt or LiveArt) with a
background whose id is not 0, on the panel, and every picture on it must have an id.
Checks for all 58 cars: every needle moves, stays inside its scale and stands on the right number while cruising; no reading
runs off its scale; engines without a turbo have no boost; the lamps go on at the start and out again; sweeps only on the
cars that really do one; no "nil" or "nan" on a screen; everything is dark and at rest after switching off; no errors.
The car tables come from CarSkin.lua, with dials_hooks.py applied in memory when it isn't in yet. Under a minute."""
import concurrent.futures
import glob
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(HERE + "/../..")
UI = ROOT + "/tools/ui_pack"
sys.path.insert(0, UI)
sys.dont_write_bytecode = True
import luau

OUT = os.environ.get("OUT") or os.path.join(os.environ.get("TEMP", "."), "dials_test")
os.makedirs(OUT, exist_ok=True)
LUA = next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), "lua")
MODULES = {"client": ["DialNeedles", "OwnDials", "OwnDialsArt", "EngineSim", "R34Mfd", "SoundPlay", "DashGauges/init", "DashGauges/Live", "DashGauges/LiveArt", "DashGauges/LiveCluster",
                      "DashGauges/Clusters", "LamboClusterArt", "SVJClusterArt"], "shared": ["CarStats", "Cars", "CarMeta", "Config", "ConfigFeel", "ConfigSounds", "Credits", "ExhaustRB26", "PartData", "LivePush"]}


def read(p):
    return open(os.path.join(ROOT, p), encoding="utf-8", newline="").read().replace("\r\n", "\n")


def carskin():
    s = read("src/client/CarSkin.lua")
    if 'ronin_ct9a = "LiveEvo6"' not in s:
        h = {"__name__": "hooks", "__file__": ROOT + "/build/moves/dials_hooks.py"}
        argv, sys.argv = sys.argv, ["x", "--check"]
        out, sys.stdout = sys.stdout, open(os.devnull, "w")
        try:
            exec(compile(open(h["__file__"], encoding="utf-8").read(), "hooks", "exec"), h)
        finally:
            sys.argv, sys.stdout = argv, out
        s = next(v for k, v in h["files"].items() if k.endswith("CarSkin.lua")).replace("\r\n", "\n")
    o = "local GALLARDO_DIALS = { { faceless = true, image = \"x\" } }\nlocal T = {}\n"
    for t in ("CLUSTER_STYLE", "CLUSTER_RECT", "DIAL_NEEDLES", "OWN_NEEDLES", "FACELESS_DIALS", "INTERIOR_DONOR"):
        m = re.search(r"^CarSkin\.%s\b[^\n]*?= (\{.*?^\})" % t, s, re.M | re.S)
        o += "T.%s = %s\n" % (t, m.group(1))
    return o + "return T\n"


def long(s):
    return "[=====[\n%s]=====]" % s


ART = None


def modules():
    """everything but the drive itself: converted once, the same for every process"""
    src = "ROBLOX=dofile(%s)\nSRC={}\n" % json.dumps(UI + "/roblox.lua")
    for side, names in MODULES.items():
        for n in names:
            p = "src/%s/%s.lua" % (side, n)
            text = open(ART, encoding="utf-8").read() if ART and n == "LamboClusterArt" else read(p)
            src += "SRC[%s]=%s\n" % (json.dumps(n), long(luau.convert(text, n)[0]))
    src += "SRC.tables=%s\n" % long(luau.convert(carskin(), "tables")[0])
    # (the real CFrames of the screens' test stage; its own modules are taken away again)
    src += "STAGE=%s\n" % long(luau.convert(read("tools/moves/screens_mock.lua"), "mock")[0].replace('file("', '(function() end)("'))
    return src, luau.convert(read("tools/moves/dials_test.lua"), "dials_test")[0]


def run(job):
    k, ids, mode, (before, after) = job
    f = OUT + "/run%d.lua" % k
    open(f, "w", encoding="utf-8").write(before + "MODE=%s\nIDS={%s}\n" % (json.dumps(mode), ",".join('"%s"' % i for i in ids)) + after)
    p = subprocess.run([LUA, f], capture_output=True, cwd=ROOT, timeout=300)
    return p.returncode, p.stdout.decode("utf-8", "replace") + p.stderr.decode("utf-8", "replace")[:1500]


def main():
    src = read("src/client/EngineSim.lua")
    ids = [i for i in re.findall(r"^\t(\w+_\w+) = (?:na|tb)\(", src, re.M) if not i.startswith("fire_")]
    assert len(ids) == 63, len(ids)  # (the fire vehicles have a plain diesel dial without lamps)
    global ART
    args = sys.argv[1:]
    if "--art" in args:
        i = args.index("--art")
        ART = args[i + 1]
        del args[i:i + 2]
    if args:
        ids = args[0].split(",")
    n = min(8, max(1, (os.cpu_count() or 4) - 1), len(ids))
    jobs = [(i, ids[i::n], "all") for i in range(n)] + [(n + i, ids[i::2], "none") for i in range(min(2, len(ids)))]
    src = modules()
    jobs.append((n + 3, ids, "real"))
    if len(ids) > 1:
        jobs.append((n + 2, ["lambrini_lp750", "ronin_cp9a", "lambrini_lp560", "bugotti_chiron"], "change"))
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(n) as ex:
        for code, out in ex.map(run, [(*j, src) for j in jobs]):
            bad += code != 0
            print(out.strip())
    print("FAIL" if bad else "PASS", "| %d cars" % len(ids))
    return bad


if __name__ == "__main__":
    sys.exit(1 if main() else 0)
