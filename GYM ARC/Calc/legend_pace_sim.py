"""GYM ARC LEGEND pace (9 Dec 2026): the plate phase (plate_pace_sim.py AFTER: gates x2, gains x1.9 a tier) for
  (a) a player who never entered the Hall of Fame (no star),
  (b) a LEGEND who entered at Alter 15 (star 1 = x2 EXP) and gets +1 star (+10% EXP) for every plate tier lifted,
  (c) an old ★5 save (reset era) on its PerksV1 floor (exp 2.0 = x3) plus its new progress stars.
Gains.lua: alterBonus *= 1 + HallOfFame.ExpOf(data) -> the multiplier is (1 + exp).
Run: python legend_pace_sim.py
"""
import math
import plate_pace_sim as P

def run(G, gates, exp_of_stars, base_stars, label):
    st = P.steps(gates, G)
    L, t, gains, i, tier_t, k = float(P.FROM_LEVEL), 0.0, P.TOP_GAINS, 0, 0.0, 0
    targets = [math.ceil(P.level_of(g)) for g in gates]
    rows = []
    while k < len(gates):
        while i < len(st) and L >= st[i][0]:
            gains = st[i][1]; i += 1
        stars = base_stars + k  # one star per plate tier already lifted
        mult = 1 + exp_of_stars(stars)
        xp_rep = 34 * gains * P.M * mult / (1 + L / 50)
        t += (2 * L + 20) / xp_rep / P.REPS; L += 1
        if L >= targets[k]:
            rows.append((P.NAMES[k], t - tier_t, t, stars + 1 if base_stars else 0)); tier_t = t; k += 1
    print(f"\n#### {label}")
    print("plate | min this tier | total min | stars after")
    for n, dt, tt, s in rows:
        print(f"{n:>5} | {dt:8.1f} | {tt:8.1f} | {s}")
    return rows

def legend(n): return 0 if n <= 0 else 1.0 + 0.10 * (n - 1)
G, GATES = 1.9, [250e6, 500e6, 1e9, 2e9, 4e9, 8e9, 16e9, 32e9]
a = run(G, GATES, lambda n: 0, 0, "(a) never entered: no star")
b = run(G, GATES, legend, 1, "(b) LEGEND from Alter 15: star 1 x2, +1 star a plate tier")
c = run(G, GATES, lambda n: max(legend(n), 2.0), 5, "(c) old reset save, ★5 floor exp 2.0 (x3) + progress stars")
print("\nside by side (minutes per tier):  none | legend | old ★5")
for x, y, z in zip(a, b, c):
    print(f"{x[0]:>5} LB  {x[1]:7.1f} | {y[1]:6.1f} | {z[1]:6.1f}")
print(f"\ntotal: none {a[-1][2]:.0f} min, legend {b[-1][2]:.0f} min, old ★5 {c[-1][2]:.0f} min")
