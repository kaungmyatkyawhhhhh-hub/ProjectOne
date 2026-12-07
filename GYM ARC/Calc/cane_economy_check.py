"""Candy cane economy check (7 Dec 2026, founder job: "is the candy cane pricing even good right now?").
Live numbers read from Config.Advent + Config.Monetization (Studio, read-only, 7 Dec):
  reps: 1 cane / 15 reps; golden cane 1/25 (1/8 in a Blizzard) = 10 canes; Blizzard 60 s of every 600 s, reps x3
  first lift of a session +5; free gift +25 a day (assumed daily); Mega Gift every 10 min: 5 + 20 burst bonus
  calendar canes (Advent.Rewards); days 14 / 21 / 24 ALSO give Gingerbread / Santa Hat / Frost Titan FREE
  no canes from daily quests; Holiday Pass x2 (399 R$); packs 150/49 R$, 500/149 R$, 1600/399 R$
Prices: Santa Hat 40, Gingerbread 200, Frost Titan 750 | Climb: Frost Scarf 400, Blizzard Aura 1500, Crown 3000 |
Saturday: Candy Cane Aura 800 (opens 12 Dec) | Frost Present 100 (repeatable sink).
Player types (founder): casual 15 min x 3 days/week, regular 40 min daily, grinder 2 h daily. Event day 0 = 7 Dec.
Rep pace: 0.7 reps/s over a session (walking, menus, stamina) = 42/min; LOW case 0.5 reps/s = 30/min.
"""
import sys

CAL = [10, 10, 15, 10, 15, 15, 100, 15, 20, 20, 20, 20, 25, 50, 25, 25, 25, 30, 30, 30, 60, 35, 40, 100]
FREE_ITEM_DAY = {14: "Gingerbread", 21: "Santa Hat", 24: "Frost Titan"}
START = 7          # 7 Dec
END = 37           # 6 Jan (day 37 = 6 Jan)


def canes_per_min(rpm, mult=1.0):
    normal = 0.9 * rpm / 15 * (1 + 9 / 25)
    bliz = 0.1 * rpm * 3 / 15 * (1 + 9 / 8)
    return (normal + bliz) * mult


def session(minutes, rpm, prices_mult=1.0):
    reps = minutes * canes_per_min(rpm)
    gift_rounds = minutes / 10 * 0.5
    return reps + gift_rounds * 25 + 5 + 25   # + first lift + free gift


def plays(kind, day):
    if kind == "casual":
        return (day - START) % 7 in (0, 2, 5)   # Mon / Wed / Sat
    return True


MINUTES = {"casual": 15, "regular": 40, "grinder": 120}


def run(kind, rpm, ladder, sat_open=12):
    canes, claimed_to, got, bought, log = 0.0, 0, {}, set(), []
    for day in range(START, END + 1):
        if not plays(kind, day):
            continue
        canes += session(MINUTES[kind], rpm)
        # calendar: every open day not yet claimed
        for d in range(claimed_to + 1, min(day, 24) + 1):
            canes += CAL[d - 1]
            if d in FREE_ITEM_DAY:
                got.setdefault(FREE_ITEM_DAY[d] + " (free cal)", day)
        claimed_to = max(claimed_to, min(day, 24))
        # buy in ladder order (skip an item the calendar already gave)
        for name, price, opens in ladder:
            if name in bought or day < opens:
                continue
            if (name + " (free cal)") in got:
                bought.add(name)
                continue
            if canes >= price:
                canes -= price
                bought.add(name)
                got[name] = day
            else:
                break
    return got, canes


def first_day_canes(kind, rpm):
    return session(MINUTES[kind], rpm) + sum(CAL[:START])


def date(day):
    return f"{day} Dec" if day <= 31 else f"{day - 31} Jan"


def report(label, ladder, rpm):
    print(f"\n== {label} (pace {rpm} reps/min) ==")
    for kind in ("casual", "regular", "grinder"):
        print(f"{kind:8} session {session(MINUTES[kind], rpm):5.0f} canes; first day incl. calendar catch-up {first_day_canes(kind, rpm):4.0f}")
        got, left = run(kind, rpm, ladder)
        cells = []
        for name, price, _ in ladder:
            d = got.get(name)
            free = got.get(name + " (free cal)")
            if d:
                cells.append(f"{name} {date(d)}")
            elif free:
                cells.append(f"{name} FREE {date(free)}")
            else:
                cells.append(f"{name} never")
        print("   " + " | ".join(cells) + f" | left {left:.0f}")
        # Frost Titan alone (save only for it)
        c, day, t = 0.0, START, None
        claimed = 0
        for day in range(START, END + 1):
            if not plays(kind, day):
                continue
            c += session(MINUTES[kind], rpm)
            for dd in range(claimed + 1, min(day, 24) + 1):
                c += CAL[dd - 1]
            claimed = max(claimed, min(day, 24))
            if c >= FROST and t is None:
                t = day
        print(f"   saving only for Frost Titan ({FROST}): {date(t) if t else 'never'}")


LIVE = [("Santa Hat", 40, 0), ("Gingerbread", 200, 0), ("Frost Titan", 750, 0), ("Frost Scarf", 400, 0),
        ("Candy Cane Aura", 800, 12), ("Blizzard Aura", 1500, 0), ("Blizzard Crown", 3000, 0)]
# Option A (recommended): the live shop stays (40 / 200 / 750); only the top of the Climb moves
PROPOSED = [("Santa Hat", 40, 0), ("Gingerbread", 200, 0), ("Frost Titan", 750, 0), ("Frost Scarf", 400, 0),
            ("Candy Cane Aura", 800, 12), ("Blizzard Aura", 2500, 0), ("Blizzard Crown", 5000, 0)]
# Option B: also Frost Titan 750 -> 1,500 (if Frost Titan must stay the chase)
OPTION_B = [("Santa Hat", 40, 0), ("Gingerbread", 200, 0), ("Frost Titan", 1500, 0), ("Frost Scarf", 400, 0),
            ("Candy Cane Aura", 800, 12), ("Blizzard Aura", 2500, 0), ("Blizzard Crown", 5000, 0)]

if __name__ == "__main__":
    for rpm in (42, 30):
        FROST = 750
        print(f"canes a minute at {rpm} reps/min: {canes_per_min(rpm):.2f} (+ Mega Gift ~1.25/min)")
        report("LIVE", LIVE, rpm)
        report("OPTION A (Aura 2,500, Crown 5,000)", PROPOSED, rpm)
        FROST = 1500
        report("OPTION B (A + Frost Titan 1,500)", OPTION_B, rpm)
