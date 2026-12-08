"""Minutes between visible rewards in the plate phase, before vs after (8 Dec 2026, owner: "our system demotivates people
after the early game"). Rewards counted: a new plate STEP (the bar gets heavier, 13 a tier), a new plate TIER, and a big
round EXP number on the main muscle (1 / 2 / 5 x 10^n). Same player as plate_pace_sim. Run: python plate_reward_gaps.py
"""
import math
import plate_pace_sim as p

def walk(gates, G, t_end=6000):
    st = p.steps(gates, G)
    L, t, gains, i = float(p.FROM_LEVEL), 0.0, p.TOP_GAINS, 0
    targets = [math.ceil(p.level_of(g)) for g in gates]
    k, ev, tiers = 0, [], []
    rounds = sorted(m * 10 ** e for e in range(7, 13) for m in (1, 2, 5))
    ri = next(j for j, r in enumerate(rounds) if r > p.shown(L))
    while t < t_end and k < len(gates):
        while i < len(st) and L >= st[i][0]:
            gains = st[i][1]; i += 1; ev.append((t, "step"))
        xp_rep = 34 * gains * p.M / (1 + L / 50)
        t += (2 * L + 20) / xp_rep / p.REPS; L += 1
        while ri < len(rounds) and p.shown(L) >= rounds[ri]:
            ev.append((t, "round")); ri += 1
        if L >= targets[k]:
            tiers.append((p.NAMES[k], t, xp_rep * p.EXP_PER_XP)); k += 1
    return ev, tiers

def table(gates, G, label):
    ev, tiers = walk(gates, G)
    print(f"\n#### {label}")
    print("tier reached | min since last tier | longest wait for ANY reward in it | EXP a rep shown (x vs 100 LB)")
    prev, base = 0.0, None
    for name, t, rep in tiers:
        inside = sorted(e for e, _ in ev if prev <= e <= t)
        pts = [prev] + inside + [t]
        gap = max(b - a for a, b in zip(pts, pts[1:]))
        base = base or rep
        print(f"  {name} LB   | {t - prev:9.1f} | {gap:7.1f} | {rep:9.3g} (x{rep / base:.1f})")
        prev = t

table(p.GATES_NOW, 1.0, "BEFORE (live)")
table([250e6, 500e6, 1e9, 2e9, 4e9, 8e9, 16e9, 32e9], 1.9, "AFTER")
