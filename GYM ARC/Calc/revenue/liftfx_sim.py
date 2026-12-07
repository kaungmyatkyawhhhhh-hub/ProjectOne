"""GYM ARC: LIFT FX sets price ladder (7 Dec 2026, worker lift-fx).
Owner: exclusive Blender-modelled lifting VFX sets, sold in the Store, each with a REAL boost while equipped (one at a time).
Perk = more CRITICAL reps (base 1/12, crit = x3 EXP) -> also shows the effect more. Perks scale with price.
Base = tricks_sim (high-ARPPU calibration + PUMPED/bundle/North Star built) with every lever at its LOW guess.
Each set = a permanent pass ("once"). A player may buy more than one (collect / switch looks), but only the top perk counts,
so a 2nd set is valued lower (value x0.55 once they own one, modelled via blocked/needs is too coarse: we use a 2nd row).
Guesses: value/impulse from the skin-perks + Gym League study. Read the % and the rank, not the Robux.
Usage: python liftfx_sim.py
"""
import sys
sys.argv = ["x"]
import tricks_sim as T
q = T.S.q

def levers(m):
    for x in T.LEVERS: x[2](m)

def ladder(prices, values, impulse=0.035, collect=True):
    names = [f"FX{i} {p}" for i, p in enumerate(prices)]
    def f(m):
        levers(m)
        for i, (p, v) in enumerate(zip(prices, values)):
            m["offers"].append({"name": names[i], "kind": "once", "price": p, "value": v, "impulse": impulse, "d0_reach": 0.1})
    return f

CASES = [
    ("A 5 sets 149/299/449/699/999", ladder([149, 299, 449, 699, 999], [1.0, 1.05, 1.1, 1.1, 1.15])),
    ("B 5 sets 99/199/349/499/799", ladder([99, 199, 349, 499, 799], [1.0, 1.05, 1.1, 1.1, 1.15])),
    ("C 4 sets 149/349/599/999", ladder([149, 349, 599, 999], [1.0, 1.08, 1.12, 1.15])),
    ("D 3 sets 199/499/899", ladder([199, 499, 899], [1.0, 1.1, 1.15])),
    ("A, low appeal (values x0.8)", ladder([149, 299, 449, 699, 999], [0.8, 0.84, 0.88, 0.88, 0.92])),
    ("A, low reach (impulse 0.02)", ladder([149, 299, 449, 699, 999], [1.0, 1.05, 1.1, 1.1, 1.15], impulse=0.02)),
    ("A, look only (values x0.55)", ladder([149, 299, 449, 699, 999], [0.55, 0.58, 0.6, 0.6, 0.63])),
]

for peak in (False, True):
    base = T.run(levers, peak)
    be = q([r["earned"] for r in base], .5)
    bc = q([r["conv"] for r in base], .5)
    print(f"\n=== {'AD PEAK (new x5, 21 d)' if peak else 'TODAY'}: base {be:,.0f} R$ earned / 30 d, conv {bc:.2%} ===")
    for label, fn in CASES:
        rs = T.run(fn, peak)
        e = [r["earned"] / be - 1 for r in rs]
        c = q([r["conv"] for r in rs], .5)
        print(f"  {label:34} {q(e,.5):+6.1%} ({q(e,.1):+.0%}..{q(e,.9):+.0%})  conv {c:.2%}")
