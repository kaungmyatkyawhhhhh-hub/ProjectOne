"""Plate Shop wall check (9 Dec 2026, founder: kids tapped BUY 72 times, 'NEED 237M MORE EXP').
Live rules (Config/PlateTiers, read 9 Dec, v3401):
  BUY tier k   needs the TOP BAR total (18 muscles added) >= NeedExp(k): 12.4M, 250M, 500M, 1B, 2B, 4B, 8B, 16B
  USE a step   needs the machine's MAIN muscle level >= Gate(k, s): tier 1 step 1 = L390 ... tier 2 step 1 = L1631
  an Alter keeps 25% of every muscle's EXP (both numbers drop); Alter goals 100 / 320 / 380 / 426 / ... / 880 (Alter 15)
Uses number_curve_sim.run (a normal free player, all 18 muscles together, calibrated to GS6 = 27 min).
Run: python plate_wall_check.py
"""
import number_curve_sim as S
NEED = [12.4e6, 250e6, 500e6, 1e9, 2e9, 4e9, 8e9, 16e9]
STEP1 = [390, 1631, 2310, 3271, 4630, 6551, 9268, 13111]
NAMES = ["100", "120", "140", "160", "180", "200", "220", "240"]
F = S.calibrate()
for label, kw in (("NOW", {}), ("FADE", dict(dim_fn=S.fade_dim, gs_levels=[9, 22, 34, 38, 47, 54]))):
    tr = []
    S.run(frac=F, minutes=600, trace=tr, **kw)
    print("\n%s (10 h of lifting)" % label)
    print("plate   can BUY at       stage   | can USE step 1 at   stage   | buy->use wait")
    for k in range(8):
        tb = next(((t, a) for t, L, a in tr if S.N_MUSCLES * S.xp_to(L) * S.EXP_PER_XP >= NEED[k]), None)
        tu = next(((t, a) for t, L, a in tr if L >= STEP1[k]), None)
        f = lambda x: ("%6.0f min  Alter %2d" % x) if x else "   never in 10 h  "
        wait = ("%5.0f min" % (tu[0] - tb[0])) if tb and tu else "  -"
        print("%s LB  %s | %s | %s" % (NAMES[k], f(tb), f(tu), wait))
    peak = max(S.N_MUSCLES * S.xp_to(L) * S.EXP_PER_XP for _, L, _ in tr)
    print("top bar peak in 10 h: %s ; highest muscle level %.0f" % (S.fmt(peak), max(L for _, L, _ in tr)))

# ---- FIX B: plates on the alter ladder. Tier k's 13 steps run between alter goals (346 -> 380 -> 426 -> 473 -> 534 ->
# 581 -> 632 -> 767 -> 880), so every tier opens in the alter climb you are on. Each plate step keeps the weight ladder's
# own rate (+15% gains per 12 levels, the Gem Mine ladder continued) instead of x1.9 a tier. Steps lifted stay usable after
# an alter (Machines.MaxStep, progress.best, 9 Dec). Question: how much faster do the alters get?
print("\nFIX B: plate steps on the alter ladder, gains +15% / 12 levels past L346 (the weight ladder continued)")
LADDER = [346, 380, 426, 473, 534, 581, 632, 767, 880]
def run_b(kw, cap):
    old = S.step_gains
    def sg(L, _old=old):
        g = _old(L)
        if L > 346: g = 153.9 * 1.15 ** ((min(L, cap) - 346) / 12) / (2.5 / 2.5)
        return g
    S.step_gains = sg
    try:
        tr = []; _, ev = S.run(frac=F, minutes=600, trace=tr, **kw); return ev, tr
    finally:
        S.step_gains = old
for label, kw in (("NOW", {}), ("FADE", dict(dim_fn=S.fade_dim, gs_levels=[9, 22, 34, 38, 47, 54]))):
    _, ev0 = S.run(frac=F, minutes=600, **kw)
    evb, tr = run_b(kw, 880)
    a0 = dict(ev0); ab = dict(evb)
    print(" %s  alters (min): " % label + ", ".join("A%d %.0f->%.0f" % (n, a0.get("Alter %d" % n, -1), ab.get("Alter %d" % n, -1)) for n in (3, 5, 8, 10, 12, 15)))
    # when each new tier's step 1 is first usable with fix B
    print("   tier opens (min): " + ", ".join("%s LB %.0f" % (NAMES[k], next((t for t, L, a in tr if L >= LADDER[k] + 1), -1)) for k in range(8)))

print("\nFIX B gains per plate TIER (smooth over its 13 steps) vs alter pace, NOW curve:")
import bisect
def run_t(G, kw):
    old = S.step_gains
    def sg(L, _old=old):
        if L <= 346: return _old(L)
        k = bisect.bisect_right(LADDER, min(L, 880)) - 1            # tiers done
        lo, hi = LADDER[k], LADDER[min(k + 1, 8)]
        frac = 0 if hi == lo else (min(L, 880) - lo) / (hi - lo)
        return 153.9 * G ** (k + frac)
    S.step_gains = sg
    try: return S.run(frac=F, minutes=600, **kw)[1]
    finally: S.step_gains = old
base = dict(S.run(frac=F, minutes=600)[1])
for G in (1.0, 1.05, 1.1, 1.15):
    ev = dict(run_t(G, {}))
    print("  x%.2f a tier: " % G + ", ".join("A%d %.0f (%+.0f)" % (n, ev.get("Alter %d" % n, -1), ev.get("Alter %d" % n, -1) - base.get("Alter %d" % n, -1)) for n in (5, 8, 10, 12, 15)))
