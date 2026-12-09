"""Fix B gate (founder, 9 Dec): build only if (1) no player's EXP a minute gets worse, (2) no owned plate gets worse,
(3) Alter 15 moves <= 15% -- counting EVERYTHING step 1 ships (FADE + Fix B) against today's live curve.
Step gains rule checked here: step i (tier k, step s) pays OLD_i = 153.9 x 1.9^(k-1+s/13) once the muscle meets its OLD gate,
else NEW_i = 153.9 x G^(k-1+s/13); usable from its NEW gate (the alter ladder). Run: python fixb_gate.py
"""
import math, bisect
import number_curve_sim as S
import plate_wall_check as W   # (re-runs its prints; fine)
LADDER = W.LADDER
EXP_PER_XP = S.EXP_PER_XP
def shown(L): return (L * L + 19 * L) * EXP_PER_XP
def level_of(e): x = e / EXP_PER_XP; return (-19 + math.sqrt(361 + 4 * x)) / 2
GATES = [250e6, 500e6, 1e9, 2e9, 4e9, 8e9, 16e9, 32e9]
old_gate, new_gate, idx = [], [], []
frm = shown(346)
for k, to in enumerate(GATES):
    for s in range(1, 14):
        old_gate.append(math.ceil(level_of(frm * (to / frm) ** (s / 13))))
        lo, hi = LADDER[k], LADDER[k + 1]
        new_gate.append(math.ceil(lo + (hi - lo) * s / 13))
        idx.append(k + s / 13)
    frm = to
def best_gains(L, G, rule):
    """the best step's gains a player at level L can lift (owning all 8 tiers)"""
    best = 153.9
    for i in range(len(idx)):
        if rule == "old":
            if L >= old_gate[i]: best = max(best, 153.9 * 1.9 ** idx[i])
        else:
            if L >= new_gate[i] or L >= old_gate[i]:
                g = 153.9 * 1.9 ** idx[i] if L >= old_gate[i] else 153.9 * G ** idx[i]
                best = max(best, g)
    return best
print("\n(1)+(2) EXP a rep of the best liftable step, all tiers owned, old vs new (G = 1.10):")
worse = []
for L in list(range(346, 20001, 1)):
    o, n = best_gains(L, 1.10, "old"), best_gains(L, 1.10, "new")
    if n < o - 1e-9: worse.append(L)
for L in (346, 380, 450, 600, 880, 1200, 1700, 2500, 5000, 13111, 18058):
    print("  L%-6d old %8.1f  new %8.1f  x%.2f" % (L, best_gains(L, 1.1, "old"), best_gains(L, 1.1, "new"), best_gains(L, 1.1, "new") / best_gains(L, 1.1, "old")))
print("  levels where new < old:", worse[:5] if worse else "none (346..20000)")
print("  owning fewer tiers: each step's usable-from level is min(new, old) and its pay max over the met gates -> never worse")

print("\n(3) Alter 15 vs today's live curve (FADE + Fix B together):")
F = S.calibrate()
def run_old():   # TODAY: plate steps at their old gates with x1.9 (a save owning the tiers; Bronze is free)
    old = S.step_gains
    S.step_gains = lambda L, _o=old: _o(L) if L <= 346 else best_gains(L, 1.9, "old")
    try: return dict(S.run(frac=F, minutes=700)[1])
    finally: S.step_gains = old
base = run_old()
flat = dict(S.run(frac=F, minutes=700)[1])
print("  live with plates owned: Alter 15 at %.0f min (no plates: %.0f)" % (base["Alter 15"], flat["Alter 15"]))
def run_with(G, kw):
    old = S.step_gains
    S.step_gains = lambda L, _o=old: _o(L) if L <= 346 else best_gains(L, G, "new")
    try: return dict(S.run(frac=F, minutes=700, **kw)[1])
    finally: S.step_gains = old
FADE = dict(dim_fn=S.fade_dim, gs_levels=[9, 22, 34, 38, 47, 54])
b15 = base["Alter 15"]
for G in (1.10, 1.07, 1.05, 1.0):
    for label, kw in (("Fix B only", {}), ("FADE + Fix B", FADE)):
        ev = run_with(G, kw)
        a = ev.get("Alter 15", float("nan"))
        print("  x%.2f %-13s Alter 15 %4.0f min (live %4.0f): %+5.1f%%   Alter 1 %.0f, Alter 2 %.0f" % (G, label, a, b15, 100 * (a - b15) / b15, ev.get("Alter 1"), ev.get("Alter 2")))
