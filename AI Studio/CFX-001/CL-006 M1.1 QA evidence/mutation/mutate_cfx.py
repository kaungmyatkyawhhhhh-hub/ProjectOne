#!/usr/bin/env python3
"""CL-006 mutation run on an ISOLATED COPY of CL-005's M1.1 src/ (never the original). One mutation at a time;
each is run against my tests (frozen M1 + post-freeze D1/RK extras). A mutant is KILLED if the set of failing tests
differs from the unmutated baseline. Usage (from CFX001_CL006/): python -I mutation/mutate_cfx.py [-j N] [ids...]"""
import json, os, re, shutil, subprocess, sys, stat
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIG = os.path.join(ROOT, "evidence", "cl005_m11_delivery_original", "CFX", "src")
WORK = os.path.join(ROOT, "mutation", "work")
LUNE = os.environ.get("LUNE", "C:/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe")
CRANE, SHIP, DROP, CFG = "client/Core/Crane.luau", "client/Core/Ship.luau", "client/Core/Drop.luau", "shared/Config.luau"

M = [  # (id, file, old, new, what a good test must notice)
 ("C01", CRANE, "if self.theta * self.thetaDot > 0 then\n\t\t\tself.thetaDot = 0\n\t\tend", "", "clamp keeps outward theta'"),
 ("C02", CRANE, "if self.theta * self.thetaDot > 0 then", "if self.theta * self.thetaDot < 0 then", "clamp zeroes inward theta' instead"),
 ("C03", CRANE, "- (self.a_t / L) * math.cos(self.theta)", "+ (self.a_t / L) * math.cos(self.theta)", "a_t sign flipped"),
 ("C04", CRANE, "- p.Damping * self.thetaDot", "", "no damping"),
 ("C05", CRANE, "-(p.Gravity / L) * math.sin(self.theta)", "-(p.Gravity / 11) * math.sin(self.theta)", "period ignores L"),
 ("C06", CRANE, "- (self.a_t / L) * math.cos(self.theta)", "- (self.a_t / L)", "cos(theta) dropped from a_t term"),
 ("C07", CRANE, "self.L = L\nend", "self.L = L\n\tself.theta, self.thetaDot = 0, 0\nend", "setLength resets the swing"),
 ("C08", CRANE, "if not on then\n\t\tself.theta, self.thetaDot = 0, 0", "if not on then\n\t\tself.theta = 0", "swing off leaves theta'"),
 ("C09", CRANE, "self.thetaDot += acc * dt\n\tself.theta += self.thetaDot * dt", "self.theta += self.thetaDot * dt\n\tself.thetaDot += acc * dt", "explicit instead of semi-implicit Euler"),
 ("C10", CRANE, "\tself.a_t = (self.v - vOld) / dt\nend", "\tif not (dist < t.SnapDistance and math.abs(vOld) < t.SnapSpeed) then self.a_t = (self.v - vOld) / dt end\nend", "snap step excluded from a_t"),
 ("C11", CRANE, "CFrame.Angles(0, 0, th / 2)", "CFrame.Angles(0, 0, -th / 2)", "container leans away from the rope"),
 ("C12", CRANE, "self.x + L * math.sin(th)", "self.x - L * math.sin(th)", "container offset mirrored"),
 ("C13", CRANE, "self.target = math.clamp(x, g.TravelMinX, g.TravelMaxX)", "self.target = x", "setTarget unclamped"),
 ("C14", CRANE, "self.v = math.clamp(v, -t.MaxSpeed, t.MaxSpeed)", "self.v = v", "speed unclamped"),
 ("C15", CRANE, "self.theta, self.thetaDot = 0, 0\n\t\tself.easing = false", "self.theta, self.thetaDot = 1e-6, 0\n\t\tself.easing = false", "ease ends off zero"),
 ("C16", CRANE, "self.easeTheta0 * (1 - self.easeTick / ticks)", "self.easeTheta0 * (1 - self.easeTick / ticks) ^ 2", "ease not linear"),
 ("C17", CRANE, "self.thetaDot = -self.easeTheta0 / seconds", "self.thetaDot = 0", "theta' not reported during ease"),
 ("C18", CRANE, "self.easeTick = 0\n\tself.easeTheta0 = self.theta", "self.easeTick = 0\n\tself.easeTheta0 = self.theta\n\tself.thetaDot = 0", "ease start zeroes theta' only (benign?)"),
 ("C19", CRANE, "math.abs(vOld) < t.SnapSpeed", "math.abs(vOld) < 50", "snap at any speed"),
 ("C20", CRANE, "dist <= vs * vs / (2 * t.Accel) + t.DecelMargin", "dist <= vs * vs / (2 * t.Accel) - 0.5", "late braking (overshoot)"),
 ("S01", SHIP, "self.target = -math.rad(", "self.target = math.rad(", "tilt sign flipped"),
 ("S02", SHIP, "2 * s.DampingRatio * w * self.rollVel", "0 * w * self.rollVel", "spring undamped"),
 ("S03", SHIP, "m >= s.WobbleMinM and m <= s.WobbleMaxM", "m >= 4 and m <= s.WobbleMaxM", "wobble missing at |M|=3"),
 ("S04", SHIP, "* CFrame.new(-p.X, -p.Y, -p.Z)\n\t\t* CFrame.new(0, self.bobY, 0)", "* CFrame.new(0, self.bobY, 0)", "pivot offset not undone"),
 ("S05", SHIP, "return self:shipCF() * CFrame.new(g.ColumnSpacing", "return CFrame.new(self.origin) * CFrame.new(0, self.bobY, 0) * CFrame.new(g.ColumnSpacing", "slot ignores tilt"),
 ("S06", SHIP, "math.floor((gx + g.TargetingOffset) / g.ColumnSpacing) + 1", "math.floor((gx + g.TargetingOffset) / g.ColumnSpacing + 0.5) + 1", "targeting rounds"),
 ("S07", SHIP, "if col < 1 or col > g.Columns then", "if col < 1 or col > g.Columns + 1 then", "column 6 accepted"),
 ("S08", SHIP, "self.toppleTo = -sign * math.rad(s.ToppleDeg)", "self.toppleTo = sign * math.rad(s.ToppleDeg)", "topple wrong direction"),
 ("S09", SHIP, "else 0\n\t\treturn\n\tend", "else 0\n\tend", "spring stays on during topple"),
 ("S10", SHIP, "if self.rockTick >= ticks then", "if false then", "rock never ends"),
 ("S11", SHIP, "self.roll = 0\n\tself.toppleTick = nil", "self.roll = 0", "reset() leaves topple on"),
 ("S12", SHIP, "self.roll = self.springRoll + wobble + rock", "self.roll = self.springRoll + rock", "state().roll excludes wobble"),
 ("S13", SHIP, "self.toppleFrom = self.roll", "self.toppleFrom = 0", "topple jumps from 0"),
 ("S14", SHIP, "if self.toppleTick ~= nil then\n\t\treturn\n\tend\n\tself.rockTick = 0", "self.rockTick = 0", "rock allowed after topple"),
 ("S15", SHIP, "self.t += dt\n\tself.bobY", "self.bobY", "bob time frozen (bob stuck)"),
 ("D01", DROP, "/ cosRoll", "/ 1", "s0 ignores roll"),
 ("D02", DROP, "self.cf = slot -- landing: exactly the live SlotCF", "self.cf = slot * CFrame.new(0, 0.05, 0)", "lands 0.05 high"),
 ("D03", DROP, "local target = slot * CFrame.new(0, self.s0, 0)", "local target = self.startCF * CFrame.new(0, -1, 0)", "phase 1 ignores the live slot"),
 ("D04", DROP, "self.s0 - 0.5 * self.cfg.Drop.FallAccel * t * t", "self.s0 - 0.5 * self.cfg.Drop.FallAccel * t", "phase 2 not quadratic"),
 ("D05", DROP, "if t >= self.T then", "if t >= self.T * 0.5 then", "drop reports done early"),
 ("D06", DROP, "local s0 = math.max((startCF.Position.Y - slot.Position.Y) / cosRoll, 0)", "local s0 = math.max((startCF.Position.Y - slot.Position.Y) / cosRoll, 0) * 0.9", "s0 too short"),
 ("K01", CFG, "MaxTheta = 0.6", "MaxTheta = 0.7", "clamp 0.7"),
 ("K02", CFG, "Damping = 1.4", "Damping = 1.0", "damping 1.0"),
 ("K03", CFG, "Gravity = 50", "Gravity = 45", "g 45"),
 ("K04", CFG, "LLoaded = 11", "LLoaded = 10.5", "L loaded 10.5"),
 ("K05", CFG, "MaxSpeed = 12", "MaxSpeed = 10", "v_max 10"),
 ("K06", CFG, "Accel = 20", "Accel = 18", "a 18"),
 ("K07", CFG, "WobbleDeg = 0.5", "WobbleDeg = 0.8", "wobble 0.8 deg"),
 ("K08", CFG, "TiltDegPerM = 2.5", "TiltDegPerM = 3", "tilt 3 deg per M"),
 ("K09", CFG, "SpringPeriod = 0.5", "SpringPeriod = 0.3", "spring period 0.3"),
 ("K10", CFG, "BobAmplitude = 0.15", "BobAmplitude = 0.3", "bob 0.3"),
 ("K11", CFG, "ColumnWeights = { -2, -1, 0, 1, 2 }", "ColumnWeights = { -2, -1, 1, 1, 2 }", "weights wrong"),
 ("K12", CFG, "FallAccel = 120", "FallAccel = 100", "fall accel 100"),
 ("K13", CFG, "ToppleSeconds = 0.6", "ToppleSeconds = 0.8", "topple 0.8 s"),
 ("K14", CFG, "RockDeg = 4", "RockDeg = 3", "rock 3 deg"),
 ("K15", CFG, "TargetingOffset = 3.25", "TargetingOffset = 3.0", "targeting offset 3.0"),
 ("K16", CFG, "TrolleyPivotY = 40", "TrolleyPivotY = 41", "pivot height 41 (AT31 more room: informational)"),
 ("K17", CFG, "DampingRatio = 0.4", "DampingRatio = 0.2", "spring damping ratio 0.2"),
 ("K18", CFG, "EaseSeconds = 0.2", "EaseSeconds = 0.3", "ease 0.3 s"),
]


def rw(path):
    os.chmod(path, stat.S_IWRITE | stat.S_IREAD)


def make_copy(dst):
    if os.path.exists(dst):
        shutil.rmtree(dst, onerror=lambda f, p, e: (rw(p), f(p)))
    shutil.copytree(ORIG, dst)
    for d, _, fs in os.walk(dst):
        for f in fs:
            rw(os.path.join(d, f))


def run_tests(src_rel, outname):
    env = dict(os.environ, CFX_IMPL="./adapter_cl005", CFX_EXTRA="1", CFX_SRC=src_rel)
    r = subprocess.run([LUNE, "run", "tests/run_m1.luau"], cwd=ROOT, env=env, capture_output=True, text=True, timeout=900)
    text = r.stdout + r.stderr
    open(os.path.join(ROOT, "mutation", "logs", outname + ".txt"), "w", encoding="utf-8").write(text)
    fails = sorted(set(re.findall(r"^\[(?:FAIL|ERROR)\]\s+(\S+)", text, re.M)))
    tot = re.findall(r"TOTAL (\d+)\s+PASS (\d+)\s+FAIL (\d+)\s+ERROR (\d+)", text)
    return fails, (tot[-1] if tot else None), text


def one(m):
    mid, f, old, new, what = m
    dst = os.path.join(WORK, mid)
    make_copy(dst)
    p = os.path.join(dst, f)
    s = open(p, encoding="utf-8").read()
    n = s.count(old)
    if n != 1:
        return dict(id=mid, what=what, error=f"pattern found {n} times", killed=None)
    open(p, "w", encoding="utf-8", newline="").write(s.replace(old, new))
    fails, tot, text = run_tests("../mutation/work/%s/" % mid, "mut_" + mid)
    return dict(id=mid, what=what, fails=fails, total=tot)


if __name__ == "__main__":
    args = sys.argv[1:]
    jobs = 4
    if args[:1] == ["-j"]:
        jobs = int(args[1]); args = args[2:]
    os.makedirs(os.path.join(ROOT, "mutation", "logs"), exist_ok=True)
    os.makedirs(WORK, exist_ok=True)
    base_fails, base_tot, _ = run_tests("../evidence/cl005_m11_delivery_original/CFX/src/", "baseline")
    print("BASELINE failing:", base_fails, base_tot, flush=True)
    sel = [m for m in M if not args or m[0] in args]
    results = []
    with ThreadPoolExecutor(jobs) as ex:
        for r in ex.map(one, sel):
            if "error" in r:
                r["killed"] = None
            else:
                new = sorted(set(r["fails"]) - set(base_fails))
                r["new_failures"] = new
                r["killed"] = bool(new) or set(r["fails"]) != set(base_fails)
            results.append(r)
            print(r["id"], "KILLED" if r.get("killed") else ("ERROR " + r["error"] if "error" in r else "SURVIVED"), r.get("new_failures", ""), "-", r["what"], flush=True)
    json.dump(dict(baseline=base_fails, results=results), open(os.path.join(ROOT, "mutation", "results.json"), "w"), indent=1)
    k = sum(1 for r in results if r.get("killed"))
    print(f"SUMMARY: {k} killed of {len(results)}; survivors: {[r['id'] for r in results if r.get('killed') is False]}; errors: {[r['id'] for r in results if r.get('killed') is None]}")
