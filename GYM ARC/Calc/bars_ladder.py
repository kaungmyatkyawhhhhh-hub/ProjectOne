"""Upgradeable bars v3 (owner 10 Dec late: weight limit + bend + faster ladder; founder: keep +5/10/15/20% rep speed).
Bars are sold in order from the start (no plate count needed); a kid buys the next bar as soon as the coins are there,
but never while the next plate is affordable (plates come first). Finds coin prices so the bars land at ~12 / 45 / 120 /
300 min on the live curve, then reports plate times vs no bars, and the bar-limit check: the bar a plate band needs must
be bought before that plate (limits: Steel up to the 100 LB band, Iron 140, Titanium 180, Ember 220, Frost 240)."""
import bars_economy_nogate as G
import plate_gate_total_exp as P
TARGET = [12, 45, 120, 300]
NEEDED_FOR = {2: 1, 4: 2, 6: 3, 8: 4}   # plate tier -> bar needed to load it fully
G.SHOW_AT = {1: 1, 2: 1, 3: 1, 4: 1}    # any bar is sold from the start
def times(prices):
    return G.run(prices, [.05, .10, .15, .20])
prices = [1000.0, 3000.0, 10000.0, 30000.0]
for _ in range(40):
    _, bt = times(prices)
    for b in range(4):
        t = bt.get(b + 1, 9999)
        prices[b] *= (TARGET[b] / t) ** 0.7 if t > 0 else 1
def nice(x):
    import math
    m = 10 ** (len(str(int(x))) - 2)
    return int(round(x / m) * m)
prices = [nice(p) for p in prices]
base, _ = G.run(None, [0] * 4)
pt, bt = times(prices)
print("prices", prices)
for b in range(1, 5): print(f"  BAR {G.BAR_NAMES[b-1]:11s} bought min {bt.get(b, float('nan')):6.0f} (target {TARGET[b-1]})")
for k in range(1, 9):
    a, c = base[k], pt[k]
    need = NEEDED_FOR.get(k)
    ok = "" if not need else ("bar first OK" if bt.get(need, 1e9) <= c else "BAR LATE!")
    print(f"  {P.NAMES[k-1]} LB plate: no bars {a:6.0f} | with bars {c:6.0f} | {(c-a)/a*100:+.1f}% {ok}")
