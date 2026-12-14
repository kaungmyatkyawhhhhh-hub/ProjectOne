"""Fix a Bot - Factory update pacing (plan, 14 Dec 2026).
Same kid model as chapter2sim.pace (live v80 numbers up to the robot washer), extended past minute 120.
Each option is a buy list: (name, price, kind, mult). kinds: line, big, routes, drone, all, none, garage, factory, belt.
'factory' = the third place: +50% everything + the assembly belt job (pays like 3 line fixes per ~20 s of play).
'belt' = more belt speed (belt job pays more). Gaps = minutes with no buy / rival / giant job / first-time moment.
Run: python factorysim.py
"""
import random

CH2 = [("helper bot", 900, "none", 1), ("fast lift", 1200, "none", 1), ("turbo", 1800, "none", 1),
       ("paint booth", 2600, "none", 1), ("second helper", 3600, "none", 1), ("BIG GARAGE", 5500, "garage", 1),
       ("gear press", 5000, "line", 1.15), ("bigger lift", 6500, "big", 1.4), ("charging wall", 8000, "routes", 1.6),
       ("arm bench", 9500, "line", 1.15), ("pro paint", 11500, "line", 1.15), ("drone boost", 14000, "drone", 1.15),
       ("crane", 17000, "big", 1.4), ("neon sign", 20000, "all", 1.08), ("night shift", 24000, "none", 1),
       ("robot washer", 28000, "line", 1.15)]
RIVALS = [("Rusty Repairs", 900), ("Bolt Bros", 2500), ("Gearhead Garage", 6000), ("Mega Mechanics", 15000),
          ("Cog City", 25000), ("Titan Tech", 45000), ("Robo Kings", 75000), ("Omega Works", 120000)]
BIG_LEN = [120, 240, 360, 600, 900]
BIG_PAY = [300, 600, 900, 1500, 2250]


def pace(buys, rivals, active=1.0, minutes=240, seed=1):
    rng = random.Random(seed)
    t = cash = earned = 0.0
    owned = set(); m = {"line": 1, "big": 1, "routes": 1, "belt": 1}
    drone_fast = big = factory = False
    ev = []; bi = ri = 0
    nb, big_end = 1, 60 + BIG_LEN[0]
    next_fix = rng.uniform(13, 20); next_drone = 15
    dt = 0.5; income_at = {}
    while t < minutes * 60:
        t += dt
        r = (2 if "turbo" in owned else 1) * m["routes"] * 20 / 30 * dt
        cash += r; earned += r
        pay = 40 * 1.5 * (1.2 if "fast lift" in owned else 1) * (1.25 if "paint booth" in owned else 1) \
            * (1.2 if "second helper" in owned else 1) * m["line"] * (1.5 if factory else 1)
        if t >= next_fix:
            if rng.random() < active:
                roll = rng.random()
                if factory and roll < 0.45:  # assembly belt job
                    gain = 3 * pay * m["belt"]; next_fix = t + rng.uniform(17, 23)
                elif big and roll < 0.7:
                    gain = 2 * pay; next_fix = t + rng.uniform(13, 19)
                else:
                    gain = pay * 1.1; next_fix = t + rng.uniform(10, 15) * (0.8 if "fast lift" in owned else 1)
            else:
                gain = pay / 2 if "helper bot" in owned else 0
                next_fix = t + (10 if "second helper" in owned else 20) * (0.5 if drone_fast else 1)
            cash += gain; earned += gain
        if big and t >= next_drone:
            cash += pay / 2; earned += pay / 2
            next_drone = t + 15 * (0.5 if drone_fast else 1)
        if t >= big_end:
            g = (BIG_PAY[nb - 1] if nb <= 5 else BIG_PAY[-1] + 250 * (nb - 5)) * m["big"] * (1.5 if factory else 1)
            cash += g; earned += g
            ev.append((t, f"giant job {nb} done")); nb += 1
            big_end = t + 20 / max(active, .3) + BIG_LEN[min(nb, 5) - 1]
        while bi < len(buys) and cash >= buys[bi][1]:
            name, price, kind, mult = buys[bi]
            cash -= price; owned.add(name); ev.append((t, f"BUY {name} ${price:,}"))
            if kind == "garage": big = True; next_drone = t + 15
            elif kind == "factory": factory = True; ev.append((t + 0.3, "NEW: first belt bot"))
            elif kind == "drone": m["line"] *= mult; drone_fast = True
            elif kind == "all": m["line"] *= mult; m["big"] *= mult; m["routes"] *= mult
            elif kind in m: m[kind] *= mult
            bi += 1
        while ri < len(rivals) and earned >= rivals[ri][1]:
            ev.append((t, f"pass {rivals[ri][0]}")); ri += 1
        if int(t) % 1800 == 0 and int(t) not in income_at and t > 1:
            income_at[int(t)] = None
    return ev, bi


def gaps(ev, start, end):
    pts = [start * 60] + sorted(t for t, _ in ev if start * 60 < t < end * 60) + [end * 60]
    g = [(pts[i + 1] - pts[i]) / 60 for i in range(len(pts) - 1)]
    return max(g), sum(1 for x in g if x > 10), g


def show(label, buys, rivals, end=240, verbose=False):
    for kid, act in (("active", 1.0), ("casual", 0.55)):
        ev, n = pace(buys, rivals, act, end)
        fac = next((t / 60 for t, e in ev if "FACTORY" in e), None)
        last = max((t / 60 for t, e in ev if e.startswith("BUY")), default=0)
        mx, over, _ = gaps(ev, 25, min(end, last + 0.01) if n == len(buys) else end)
        print(f"{label:34} {kid:6}: Factory at {fac and round(fac, 1)} min, buys {n}/{len(buys)}, "
              f"last buy {last:5.1f} min, longest gap (min 25 to last buy) {mx:4.1f} min, gaps >10: {over}")
        if verbose and kid == "active":
            for t, e in ev:
                if t > 85 * 60: print(f"      {t / 60:6.1f}  {e}")


# ---- options ----
A = CH2 + [("FACTORY", 60000, "factory", 1)]
FACTORY_LIST = [("belt speed", 30000, "belt", 1.25), ("part sorter", 38000, "line", 1.15),
                ("welding arm", 48000, "belt", 1.25), ("big conveyor", 60000, "line", 1.15),
                ("paint robot", 75000, "line", 1.15), ("mega crane", 90000, "big", 1.4),
                ("second belt", 110000, "belt", 1.3), ("robot boss office", 135000, "all", 1.1),
                ("rocket test pad", 165000, "line", 1.15), ("golden factory", 200000, "all", 1.15)]
NEW_RIVALS = RIVALS + [("Mech Empire", 180000), ("Gigabolt", 260000), ("Steel Giants", 360000), ("Bot Lord", 500000)]
B = CH2 + [("FACTORY", 60000, "factory", 1)] + FACTORY_LIST
# C: Factory sooner (40k right after the crane); neon / night shift / washer move after it
C = CH2[:13] + [("FACTORY", 40000, "factory", 1)] + [CH2[13], CH2[14], CH2[15]] + FACTORY_LIST
# D: like C, but a cheaper step before the Factory so the save-up gap shrinks
D = CH2[:13] + [("BUILDER'S PERMIT (Factory deposit)", 15000, "none", 1), ("FACTORY", 30000, "factory", 1)] \
    + [CH2[13], CH2[14], CH2[15]] + FACTORY_LIST

if __name__ == "__main__":
    show("A: Factory $60k after washer, no list", A, RIVALS, 180)
    show("B: A + 10-item Factory list", B, NEW_RIVALS)
    show("C: Factory $40k after crane + list", C, NEW_RIVALS)
    show("D: C split: $15k permit + $30k", D, NEW_RIVALS, verbose=True)


def ladder(p0, ratio, names_kinds):
    out, p = [], p0
    for name, kind, mult in names_kinds:
        out.append((name, int(round(p / 500) * 500), kind, mult)); p *= ratio
    return out


ITEMS_E = [("belt speed", "belt", 1.2), ("part sorter", "line", 1.12), ("welding arm", "belt", 1.2),
           ("big conveyor", "line", 1.12), ("paint robot", "line", 1.12), ("mega crane", "big", 1.3),
           ("second belt", "belt", 1.2), ("spare-part shop", "line", 1.12), ("robot boss office", "all", 1.08),
           ("rocket test pad", "line", 1.12), ("factory lights", "line", 1.12), ("golden factory", "all", 1.12)]


def tune():
    best = None
    for fprice in (40000, 45000, 50000):
        for p0 in (30000, 35000, 40000):
            for ratio in (1.12, 1.15, 1.18):
                buys = CH2 + [("FACTORY", fprice, "factory", 1)] + ladder(p0, ratio, ITEMS_E)
                worst = 0; rows = []
                for act in (1.0, 0.55):
                    ev, n = pace(buys, NEW_RIVALS, act, 300)
                    last = max(t / 60 for t, e in ev if e.startswith("BUY"))
                    mx, over, _ = gaps(ev, 25, last + .01)
                    worst = max(worst, mx); rows.append((act, n, len(buys), round(last), round(mx, 1)))
                if best is None or worst < best[0]: best = (worst, fprice, p0, ratio, rows)
                print(f"Factory ${fprice:,}, list from ${p0:,} x{ratio}: worst gap {worst:4.1f} min  {rows}")
    print("BEST", best)


if __name__ == "__main__":
    tune()
