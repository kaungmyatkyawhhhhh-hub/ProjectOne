"""Fix a Bot - chapter 2 (Big Garage, v78) kid sims, 14 Dec 2026.
A) Pacing: when does something NEW happen, minute 0-120, on the BUILT numbers (ShopComputer, Ladder, RepairQueue,
   ArmJob, BigJob, FleetTrial). Active kid (plays all the time) and casual kid (55% of the time at the line).
B) Busy screen, minute 40-50 of a late save: every HUD pop the kid sees. The HUD's '+$' pop fires on ANY cash
   jump >= $40 (RepairWorkOrder LocalScript), so passive income (drones, drone line) pops too.
Estimates, not measurements. Run: python chapter2sim.py
"""
import random, statistics as st

LADDER = [("gear press", 5000, "line", 1.15), ("bigger lift", 6500, "big", 1.4), ("charging wall", 8000, "routes", 1.6),
          ("arm bench", 9500, "line", 1.15), ("pro paint", 11500, "line", 1.15), ("drone boost", 14000, "drone", 1.15),
          ("crane", 17000, "big", 1.4), ("neon sign", 20000, "all", 1.08), ("night shift", 24000, "none", 1),
          ("robot washer", 28000, "line", 1.15)]
BUYS = [("helper bot", 900), ("fast lift", 1200), ("turbo", 1800), ("paint booth", 2600), ("second helper", 3600),
        ("BIG GARAGE", 5500)] + [(n, p) for n, p, _, _ in LADDER]
RIVALS = [("Rusty Repairs", 900), ("Bolt Bros", 2500), ("Gearhead Garage", 6000), ("Mega Mechanics", 15000),
          ("Cog City", 25000), ("Titan Tech", 45000), ("Robo Kings", 75000), ("Omega Works", 120000)]
BIG_LEN = [120, 240, 360, 600, 900]
BIG_PAY = [300, 600, 900, 1500, 2250]


def pace(active=1.0, minutes=120, seed=1):
    rng = random.Random(seed)
    t, cash, earned = 0.0, 0.0, 0.0
    owned = set()
    line_m = big_m = route_m = 1.0
    drone_fast = False
    big = False
    events = []
    bi = ri = 0
    nb, big_end = 1, 60 + BIG_LEN[0]
    fixes = 0
    next_fix = rng.uniform(13, 20)
    next_drone = 15
    arm_first = None
    dt = 0.5
    while t < minutes * 60:
        t += dt
        # routes: (9 + 11) per 30 s
        r = (2 if "turbo" in owned else 1) * route_m * 20 / 30 * dt
        cash += r; earned += r
        pay = 40 * 1.5 * (1.2 if "fast lift" in owned else 1) * (1.25 if "paint booth" in owned else 1) \
            * (1.2 if "second helper" in owned else 1) * line_m
        # the kid's own work: line fixes, or the arm job (2 fixes, ~16 s) after the Big Garage
        if t >= next_fix:
            if rng.random() < active:
                if big and rng.random() < 0.4:
                    gain = 2 * pay; next_fix = t + rng.uniform(13, 19)
                    if arm_first is None: arm_first = t; events.append((t, "NEW: first stuck arm fixed"))
                else:
                    gain = pay * 1.1; next_fix = t + rng.uniform(10, 15) * (0.8 if "fast lift" in owned else 1)
                    fixes += 1
                    if fixes % 3 == 0 and fixes // 3 <= 12: events.append((t, f"new customer #{fixes // 3}"))
            else:  # away from the line: a helper drone fixes it for half
                gain = pay / 2 if "helper bot" in owned else 0
                next_fix = t + (10 if "second helper" in owned else 20) * (0.5 if drone_fast else 1)
            cash += gain; earned += gain
        if big and t >= next_drone:
            cash += pay / 2; earned += pay / 2
            next_drone = t + 15 * (0.5 if drone_fast else 1)
        if t >= big_end:  # giant job done; an active kid collects within ~20 s
            g = (BIG_PAY[nb - 1] if nb <= 5 else BIG_PAY[-1] + 250 * (nb - 5)) * big_m
            cash += g; earned += g
            events.append((t, f"giant job {nb} done"))
            nb += 1
            big_end = t + 20 / max(active, .3) + BIG_LEN[min(nb, 5) - 1]
        while bi < len(BUYS) and cash >= BUYS[bi][1]:
            name, price = BUYS[bi]
            cash -= price; owned.add(name)
            events.append((t, f"BUY {name} ${price:,}"))
            if name == "BIG GARAGE": big = True; next_drone = t + 15
            for n, p, kind, m in LADDER:
                if n == name:
                    if kind == "line": line_m *= m
                    elif kind == "big": big_m *= m
                    elif kind == "routes": route_m *= m
                    elif kind == "drone": line_m *= m; drone_fast = True
                    elif kind == "all": line_m *= m; big_m *= m; route_m *= m
            bi += 1
        while ri < len(RIVALS) and earned >= RIVALS[ri][1]:
            events.append((t, f"pass {RIVALS[ri][0]}")); ri += 1
    return events, cash


def gaps(events, minutes, after=25):
    big = sorted(t for t, e in events if not e.startswith("new customer"))
    pts = [after * 60] + [t for t in big if t > after * 60] + [minutes * 60]
    return [(pts[i + 1] - pts[i]) / 60 for i in range(len(pts) - 1)]


def report_pace():
    for label, act in (("active kid", 1.0), ("casual kid", 0.55)):
        ev, _ = pace(act)
        g = gaps(ev, 120)
        buys = [e for e in ev if e[1].startswith("BUY")]
        print(f"\n== PACING, {label}: {len(buys)}/{len(BUYS)} buys in 120 min; longest gap after min 25: {max(g):.1f} min; "
              f"gaps over 10 min: {sum(1 for x in g if x > 10)}")
        for t, e in ev:
            if not e.startswith("new customer"):
                print(f"  {t / 60:6.1f}  {e}")


# ---------- B) busy screen, minutes 40-50 of a late save (Big Garage + most of the list) ----------
def busy(v, age, rng, T=600):
    """v0 = live: every cash jump >= $40 pops (centre-high). v1 = passive income (drones, drone line, routes)
    does not pop: it only ticks the cash number. v3 = the rival pop waits for a phone message to finish. v2 = also no HUD pop for pay the world already shows
    (the test card on a line fix, the +$ billboard on an arm job): one value shown once. Giant jobs, rivals still pop."""
    slots = 3 if age < 10 else 3.5
    wps = 1.5 if age < 9 else 3.0
    ev = []
    t = rng.uniform(3, 8)
    while t < T:  # the kid's own fixes / arm jobs
        arm = rng.random() < 0.4
        ev.append((t, "armpay" if arm else "fix"))
        t += rng.uniform(13, 19) if arm else rng.uniform(9, 14)
    t = rng.uniform(0, 7.5)
    while t < T:  # drone line (drone boost: 7.5 s)
        ev.append((t, "drone")); t += 7.5
    t = rng.uniform(0, 30)
    while t < T:  # Bot A / Bot B route pays ($31 / $38 with turbo+charger: under $40, no pop) -> skip
        t += 30
    for k, at in (("rank", rng.uniform(100, 500)), ("box", rng.uniform(50, 550)), ("bigdone", rng.uniform(200, 400))):
        ev.append((at, k))
    ev.sort()
    shown = []
    pop_free = 0.0
    def centre(t0, words, name, key):
        nonlocal pop_free
        t0 = max(t0, pop_free); dur = max(1.8, words / 1.5 + .5); pop_free = t0 + dur
        shown.append((t0, t0 + dur, "centre", 1.5, key, words, name))
    phone = [(t0, t0 + 6) for t0, k in ev if k == "bigdone"]
    def after_phone(t0):  # v3: the rival pop waits while a phone message is up (one KEY at a time)
        if v < 3: return t0
        for a, b in phone:
            if a - 2.5 < t0 < b: t0 = b + .3
        return t0
    for t0, k in ev:
        if k == "fix":
            if v < 2: shown.append((t0, t0 + 1.5, "centrehigh", 1, False, 1, "+$ own fix"))
            shown.append((t0, t0 + 2.4, "world", 0.5, False, 0, "test card"))
        elif k == "armpay":
            if v < 2: shown.append((t0, t0 + 1.5, "centrehigh", 1, False, 1, "+$ arm"))
            shown.append((t0, t0 + 2, "world", 0.5, False, 0, "+$ billboard"))
        elif k == "drone":
            if v == 0: shown.append((t0, t0 + 1.5, "centrehigh", 1, False, 1, "+$ drone"))
        elif k == "rank": centre(after_phone(t0), 3, "You passed X", True)
        elif k == "box": shown.append((t0, t0 + 8, "corner", 0.5, True, 4, "box at your door"))
        elif k == "bigdone": shown.append((t0, t0 + 6, "corner", 1, True, 8, "phone: big job done"))
    base = 2.0  # pill, rival line, arrow, hover
    over = 0.0; keys = missed = 0; coll = 0; run_over = 0.0
    dt = 0.25; t = 0.0
    while t < T:
        load = base + sum(w for s, e, r, w, *_ in shown if s <= t < e)
        if load > slots:
            run_over += dt
        else:
            if run_over >= .5: over += run_over
            run_over = 0
        t += dt
    for s, e, r, w, key, words, name in shown:
        if not key: continue
        keys += 1
        same = [x for x in shown if x is not None and x[2] == r and x[0] < e and x[1] > s and x[6] != name]
        load = base + sum(x[3] for x in shown if x[0] <= s + .5 < x[1])
        if (e - s) < words / wps - 1e-6 or load > slots + 1:
            missed += 1
    hi = sorted(x[0] for x in shown if x[2] == "centrehigh")
    coll = sum(1 for a, b in zip(hi, hi[1:]) if b - a < 1.5)
    return over, missed / max(keys, 1), coll


def report_busy():
    print("\n== BUSY SCREEN, min 40-50 of a late save (250 kids per row)")
    for v, label in ((0, "v0 live: every cash jump >= $40 pops"), (1, "v1 passive income does not pop"),
                     (2, "v2 + no HUD pop when the world shows $"), (3, "v3 + rival pop waits for the phone")):
        for age in (7, 10):
            rng = random.Random(7 + v * 10 + age)
            r = [busy(v, age, rng) for _ in range(250)]
            print(f"  {label:42} age {age:2}: overload {st.mean(x[0] for x in r):5.1f} s/10 min, "
                  f"KEY missed {100 * st.mean(x[1] for x in r):4.1f}%, '+$' pops overlapping {st.mean(x[2] for x in r):5.1f}")


if __name__ == "__main__":
    report_pace()
    report_busy()
