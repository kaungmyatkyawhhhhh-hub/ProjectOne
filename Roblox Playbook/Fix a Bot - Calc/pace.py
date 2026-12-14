"""Fix a Bot - after the rain kit: when does something NEW happen? (14 Dec 2026)
Live income (v70, an active kid): repair line $40 per ~17 s = $141/min, routes $9 + $11 per 30 s = $40/min,
big jobs about $150/min early. Upgrades multiply the part they touch. Rule (K03): a goal 10 min away = quitting;
target: something new at least every ~4 min up to 90 min.
"""

def run(ladder, rivals, minutes=90, kinds_every_fixes=3, kinds=12):
    line, routes, big = 141.0, 40.0, 150.0
    cash, earned, t, fix_t = 0.0, 0.0, 0.0, 0.0
    events = []
    i = r = 0
    fixes = 0
    while t < minutes * 60:
        dt = 1.0
        inc = (line + routes + big) / 60
        cash += inc * dt; earned += inc * dt; t += dt
        fixes_now = int(t * line / 40 / 60 * 40 / 40)  # one fix per 40$ of line income
        if fixes_now // kinds_every_fixes > fixes // kinds_every_fixes and fixes_now // kinds_every_fixes <= kinds:
            events.append((t, f"new customer #{fixes_now // kinds_every_fixes}"))
        fixes = fixes_now
        while i < len(ladder) and cash >= ladder[i][1]:
            name, price, part, mult = ladder[i]
            cash -= price
            if part == "line": line *= mult
            elif part == "routes": routes *= mult
            elif part == "big": big *= mult
            elif part == "all": line *= mult; routes *= mult; big *= mult
            events.append((t, f"BUY {name} ${price}"))
            i += 1
        while r < len(rivals) and earned >= rivals[r][1]:
            events.append((t, f"pass {rivals[r][0]}"))
            r += 1
    # big job lengths 2,4,6,10,15 then 15
    tb, n = 30, 0
    for L in [120, 240, 360, 600, 900] + [900] * 10:
        tb += L + 20
        n += 1
        if tb < minutes * 60: events.append((tb, f"big job {n} done"))
    events.sort()
    return events, line + routes + big


def report(label, ladder, rivals):
    ev, inc = run(ladder, rivals)
    big = [e for e in ev if not e[1].startswith("new customer") and not e[1].startswith("big job")]
    times = [0] + [e[0] for e in big] + [90 * 60]
    gaps = [(times[k + 1] - times[k]) / 60 for k in range(len(times) - 1)]
    print(f"\n== {label}: {len(big)} big moments in 90 min, longest gap {max(gaps):.1f} min, income at 90 min ${inc:,.0f}/min")
    for t, what in big:
        print(f"  {t/60:5.1f} min  {what}")
    late = [g for g, s in zip(gaps, times) if s > 25 * 60]
    print(f"  gaps after minute 25: " + ", ".join(f"{g:.0f}" for g in late))


LIVE_LADDER = [("toolkit", 300, "line", 1.25), ("helper bot", 900, "line", 1.3), ("turbo", 1800, "routes", 2.0)]
LIVE_RIVALS = [("Rusty Repairs", 900), ("Bolt Bros", 2500), ("Gearhead Garage", 6000), ("Mega Mechanics", 15000)]

PLAN_LADDER = LIVE_LADDER[:2] + [
    ("fast lift", 1200, "line", 1.2),
    ("turbo", 1800, "routes", 2.0),
    ("paint booth", 2600, "line", 1.3),
    ("second helper", 3800, "line", 1.25),
    ("BIG GARAGE (new: stuck arms, 2 lines)", 6500, "all", 1.6),
    ("gear press", 6000, "line", 1.25),
    ("bigger lift (giant x3)", 9000, "big", 1.6),
    ("charging wall", 13000, "routes", 1.8),
    ("pro paint", 18000, "line", 1.3),
    ("third helper", 25000, "line", 1.25),
    ("crane", 34000, "big", 1.6),
    ("night shift (offline x2)", 45000, "all", 1.15),
    ("FACTORY (next chapter)", 90000, "all", 1.0),
]
PLAN_RIVALS = LIVE_RIVALS + [("Cog City", 30000), ("Titan Tech", 60000), ("Robo Kings", 110000), ("Omega Works", 200000)]

if __name__ == "__main__":
    report("live v70", LIVE_LADDER, LIVE_RIVALS)
    report("plan: Big Garage chapter", PLAN_LADDER, PLAN_RIVALS)

PLAN2 = LIVE_LADDER[:2] + [
    ("fast lift", 1200, "line", 1.2),
    ("turbo", 1800, "routes", 2.0),
    ("paint booth", 2600, "line", 1.25),
    ("second helper", 3600, "line", 1.2),
    ("BIG GARAGE (stuck arms, 2nd line)", 5500, "all", 1.5),
    ("gear press", 5000, "line", 1.15),
    ("bigger lift (giant x3)", 6500, "big", 1.4),
    ("charging wall", 8000, "routes", 1.6),
    ("arm bench", 9500, "line", 1.15),
    ("pro paint", 11500, "line", 1.15),
    ("third helper", 14000, "line", 1.15),
    ("crane", 17000, "big", 1.4),
    ("neon sign (+rank)", 20000, "all", 1.08),
    ("night shift (offline x2)", 24000, "all", 1.1),
    ("robot washer", 28000, "line", 1.15),
    ("FACTORY (next chapter)", 60000, "all", 1.0),
]
PLAN2_RIVALS = LIVE_RIVALS + [("Cog City", 25000), ("Titan Tech", 45000), ("Robo Kings", 75000), ("Omega Works", 120000)]
if __name__ == "__main__":
    report("plan v2: smaller, more frequent steps", PLAN2, PLAN2_RIVALS)
