"""Impatient-kid check for upgradeable bars (10 Dec 2026, plates-vip). Uses bars_economy.run (chosen set: 15K/60K/150K/350K,
rep speed +5/10/15/20%). Gaps between 'something new to buy' moments (plates + bars) in hours 1.5-30, and how many
impatient kids (patience drawn 20-90 min between new things, per age) quit in a gap, with and without bars. Bar
friction: a kid who wants the next plate but must first buy a bar loses patience x0.8 if the bar was NOT shown
before (we show it at 60% of the plate's gate, so: shown)."""
import random
import bars_economy as B
random.seed(3)
PR, BO = [15e3, 60e3, 150e3, 350e3], [.05, .10, .15, .20]
base, _ = B.run(None, [0, 0, 0, 0])
pt, bt = B.run(PR, BO, speed=True)
def gaps(times):
    ts = sorted(t for t in times if 90 <= t <= 1800)
    ts = [90] + ts
    return [b - a for a, b in zip(ts, ts[1:])]
g0 = gaps(base.values()); g1 = gaps(list(pt.values()) + list(bt.values()))
print("events 1.5h-30h  no bars:", len(g0), "longest gap", round(max(g0)), "min | with bars:", len(g1), "longest gap", round(max(g1)), "min")
def quit_share(gs, n=4000):
    q = 0
    for _ in range(n):
        age = random.choice(range(7, 14))
        patience = random.uniform(20, 90) * (1.3 if age >= 11 else 1.0) * 6   # minutes of play they give one goal (multi-session)
        if any(g > patience for g in gs): q += 1
    return q / n
print("kids who hit a gap longer than their patience: no bars %.0f%% | with bars %.0f%%" % (quit_share(g0) * 100, quit_share(g1) * 100))
for name, t in sorted(list(("plate " + B.P.NAMES[k-1], v) for k, v in pt.items()) + list(("BAR " + B.BAR_NAMES[k-1], v) for k, v in bt.items()), key=lambda x: x[1]):
    print(f"  {t:6.0f} min  {name}")
