"""GYM ARC number curve (9 Dec 2026). Owner: "in other games the number changes slowly at start. for us its opposite".
Maps what a normal free player SEES per rep and in total over minutes 0-60 and hours 1-8, from the live config (read
from Studio v3401, read-only):
  xp per rep (main muscle) = 34 x 1.095 (TempoScale) x step gains x Total x quality x gym x alter / (1 + L/50)
  Total = 1 + (spurt bonus - 1) + boosts ; shown EXP = xp x 98.04 ; muscle xp to level L = L^2 + 19 L
  Starter bench steps unlock at 0/3/7/12/18/25/33/42/52/64/78/95 with gains 1 .. 8.2, then +15% a step every ~12 levels
  to 153.9 at level 346 (Pro / PL / Gem Mine), then plates (see plate_pace_sim.py).
  Growth Spurts need level 9/20/31/34/41/47 (bonus 1.36/1.71/2.07/2.43/3.15/4.3); Alters need 100/320/380/426/449/...
  (bonus x1.15 .. x3.25 at Alter 15 = 880).
Assumptions (marked): 18 muscles move together (the HUD EXP = their sum); ~41 reps a minute; quality 1.35 (PUMPED part
time, BIG REP, POWER RING); trainers +0.3; gym scale 1 -> 1.25 (L100) -> 1.5 (L200) -> 2.5 (L280). The typical muscle's
share of a rep (FRAC) is calibrated so Growth Spurt 6 lands at the owner's 27-min target.
Variants: NOW, and SOFT (the per-rep number shown grows: see the note) -- the economy (levels / minutes) is the same in
both; only what is DISPLAYED changes, except variant TUNED which softens the diminish and retunes the goals.
Run: python number_curve_sim.py
"""
import math

EXP_PER_XP = 98.04
N_MUSCLES = 18
REPS_MIN = 41
Q = 1.35
TEMPO = 1.15 / 1.05
STARTER = [(0, 1.0), (3, 1.3), (7, 1.65), (12, 2.05), (18, 2.5), (25, 3.0), (33, 3.6), (42, 4.3), (52, 5.1), (64, 6.0), (78, 7.0), (95, 8.2)]
GS = [(9, 1.36), (20, 1.71), (31, 2.07), (34, 2.43), (41, 3.15), (47, 4.3)]
ALTERS = [100, 320, 380, 426, 449, 473, 509, 534, 547, 565, 581, 612, 632, 767, 880]

def alter_bonus(n): return 1.0 if n == 0 else 1.0 + 0.15 * n
def step_gains(L):
    g = 1.0
    for lv, gg in STARTER:
        if L >= lv: g = gg
    if L > 95: g = 8.2 * 1.15 ** min((L - 95) / 12, (346 - 95) / 12)
    return g
FADE_UNTIL = 2  # FADE runs until Alter 2 (the 100 -> 320 goal jump is the biggest wall)
KEEP = 0.25  # Config/Alters.KeepShare: an alter keeps 25% of each muscle's EXP (read 9 Dec)
def coin_step(L):
    return 2 + sum(1 for lv, _ in STARTER[2:] if L >= lv) + (max(0, int((min(L, 346) - 95) // 12)) if L > 95 else 0)
def gym(L): return 2.5 if L >= 280 else 1.5 if L >= 200 else 1.25 if L >= 100 else 1.0
def xp_to(L): return L * L + 19 * L

def fade_dim(L):
    """FADE: half speed at L100 (not 50) up to L150, then back to the live curve by L346 (plates unchanged)"""
    now, soft = 1 / (1 + L / 50), 1 / (1 + L / 100)
    w = 1.0 if L <= 150 else 0.0 if L >= 346 else 1 - (L - 150) / 196
    return now + (soft - now) * w

def run(dim_level=50.0, dim_pow=1.0, gs_levels=None, alter_levels=None, frac=None, minutes=480, dt=0.05, dim_fn=None, trace=None):
    gs_levels = gs_levels or [g for g, _ in GS]
    alter_levels = alter_levels or ALTERS
    L, t, spurts, alters = 0.0, 0.0, 0, 0
    best, coins = 0.0, 0.0
    events, samples = [], {}
    marks = [0.05, 1, 2, 5, 10, 20, 30, 45, 60, 120, 240, 480]
    while t <= minutes + 1e-9:
        bonus = GS[spurts - 1][1] if spurts else 1.0
        total = 1 + (bonus - 1) + 0.3
        dim = dim_fn(L) if dim_fn and alters < FADE_UNTIL else 1 / (1 + L / dim_level) ** dim_pow
        xp_rep = 34 * TEMPO * step_gains(L) * total * Q * gym(best) * alter_bonus(alters) * dim
        for m in marks:
            if m not in samples and t >= m:
                samples[m] = dict(L=L, spurts=spurts, alters=alters, xp_rep=xp_rep, exp=N_MUSCLES * xp_to(L) * EXP_PER_XP, coins=coins)
        if trace is not None: trace.append((t, L, alters))
        gain = xp_rep * frac * REPS_MIN * dt   # typical muscle's xp this slice
        cap = gs_levels[spurts] if spurts < len(gs_levels) else math.inf
        # level from xp
        x = xp_to(L) + gain
        L = min((-19 + math.sqrt(361 + 4 * x)) / 2, cap)
        if spurts < len(gs_levels) and L >= gs_levels[spurts]:
            spurts += 1; events.append(("GS%d" % spurts, t))
        best = max(best, L); coins += coin_step(L) * REPS_MIN * dt
        if alters < len(alter_levels) and spurts == len(gs_levels) and L >= alter_levels[alters]:
            alters += 1; events.append(("Alter %d" % alters, t))
            L = (-19 + math.sqrt(361 + 4 * KEEP * xp_to(L))) / 2   # the alter reset
        t += dt
    return samples, events

def calibrate(**kw):
    lo, hi = 0.01, 2.0
    for _ in range(40):
        mid = (lo + hi) / 2
        _, ev = run(frac=mid, minutes=60, **kw)
        t6 = dict(ev).get("GS6", 999)
        if t6 > 27: lo = mid
        else: hi = mid
    return (lo + hi) / 2

def fmt(x):
    for u, d in (("B", 1e9), ("M", 1e6), ("K", 1e3)):
        if abs(x) >= d: return "%.1f%s" % (x / d, u)
    return "%.1f" % x

if __name__ == "__main__":
    F = calibrate()
    s, ev = run(frac=F)
    print("FRAC (typical muscle's share of a rep, calibrated to GS6 = 27 min): %.3f" % F)
    print("milestones NOW:", ", ".join("%s %.1f min" % e for e in ev[:12]))
    first = s[0.05]["xp_rep"]
    print("\n NOW  min   level  stage        EXP shown/rep  STR/rep (=xp/first)   HUD EXP    rep as %% of HUD total")
    for m in sorted(s):
        r = s[m]
        stage = ("Alter %d" % r["alters"]) if r["alters"] else ("GS%d" % r["spurts"])
        pct = 100 * r["xp_rep"] * EXP_PER_XP / r["exp"] if r["exp"] > 0 else float("inf")
        print("  %6.2f  %6.1f  %-8s  %12s  %10.1f  %14s   %8.3f%%" % (m, r["L"], stage, fmt(r["xp_rep"] * EXP_PER_XP), r["xp_rep"] / first, fmt(r["exp"]), pct))
    # gaps between milestones
    prev = 0.0
    print("\n minutes between milestones (NOW):", ", ".join("%s +%.1f" % (n, t - p) for (n, t), p in zip(ev, [0.0] + [e[1] for e in ev])))

    # TUNED: softer diminish (half speed at L=100, not 50), goals raised so GS1..GS6 and Alter 1 keep their minutes
    print("\n--- TUNED: diminish half at L100, goals retuned to the same minutes ---")
    targets = dict(ev)
    def tune():
        gs = [g for g, _ in GS]; al = list(ALTERS)
        for k in range(len(gs)):
            lo, hi = (gs[k - 1] if k else 1), 400
            for _ in range(30):
                mid = (lo + hi) / 2
                trial = gs[:k] + [mid] + [max(mid + 1, g) for g in gs[k + 1:]]
                _, e = run(dim_level=100, gs_levels=trial, alter_levels=al, frac=F, minutes=90)
                tk = dict(e).get("GS%d" % (k + 1), 999)
                if tk < targets["GS%d" % (k + 1)]: lo = mid
                else: hi = mid
            gs[k] = (lo + hi) / 2
            gs[k + 1:] = [max(gs[k] + 1, g) for g in gs[k + 1:]]
        return gs, al
    gs2, al2 = tune()
    s2, ev2 = run(dim_level=100, gs_levels=gs2, frac=F)
    print("GS goals NOW", [g for g, _ in GS], "-> TUNED", [round(g) for g in gs2])
    print("milestones TUNED:", ", ".join("%s %.1f min" % e for e in ev2[:12]))
    first2 = s2[0.05]["xp_rep"]
    for m in sorted(s2):
        r = s2[m]
        stage = ("Alter %d" % r["alters"]) if r["alters"] else ("GS%d" % r["spurts"])
        print("  %6.2f  %6.1f  %-8s  %12s  %10.1f" % (m, r["L"], stage, fmt(r["xp_rep"] * EXP_PER_XP), r["xp_rep"] / first2))

    print("\n--- FADE (until Alter 2): softer below L150, live curve by L346; GS goals retuned to the same minutes ---")
    def tune_fade():
        gs = [g for g, _ in GS]
        for k in range(len(gs)):
            lo, hi = (gs[k - 1] if k else 1), 400
            for _ in range(30):
                mid = (lo + hi) / 2
                trial = gs[:k] + [mid] + [max(mid + 1, g) for g in gs[k + 1:]]
                _, e = run(dim_fn=fade_dim, gs_levels=trial, frac=F, minutes=90)
                if dict(e).get("GS%d" % (k + 1), 999) < targets["GS%d" % (k + 1)]: lo = mid
                else: hi = mid
            gs[k] = (lo + hi) / 2
            gs[k + 1:] = [max(gs[k] + 1, g) for g in gs[k + 1:]]
        return gs
    gs3 = tune_fade()
    s3, ev3 = run(dim_fn=fade_dim, gs_levels=gs3, frac=F)
    print("GS goals FADE", [round(g) for g in gs3])
    print("milestones FADE:", ", ".join("%s %.1f min" % e for e in ev3[:8]), "... Alter 15 %.0f min (NOW %.0f)" % (dict(ev3).get("Alter 15", -1), dict(ev).get("Alter 15", -1)))
    print("alters NOW :", ", ".join("%s %.0f" % e for e in ev if e[0].startswith("Alter")))
    print("alters FADE:", ", ".join("%s %.0f" % e for e in ev3 if e[0].startswith("Alter")))
    for m in sorted(s3):
        r = s3[m]
        stage = ("Alter %d" % r["alters"]) if r["alters"] else ("GS%d" % r["spurts"])
        print("  %6.2f  %6.1f  %-8s  %12s  %10.1f   (NOW %s)  coins %s (NOW %s)" % (m, r["L"], stage, fmt(r["xp_rep"] * EXP_PER_XP), r["xp_rep"] / s3[0.05]["xp_rep"], fmt(s[m]["xp_rep"] * EXP_PER_XP), fmt(r["coins"]), fmt(s[m]["coins"])))
    print("dim at L346: NOW %.4f FADE %.4f (plates start here: identical)" % (1 / (1 + 346 / 50), fade_dim(346)))
