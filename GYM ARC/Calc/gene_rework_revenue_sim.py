"""Gene rework revenue sim (10 Dec 2026, payer-conversion). Monte Carlo of DNA/roll sales, today vs after the rework.

What it models (per player, 10-minute steps, 30 days of daily cohorts at the 4-8 Dec player level):
  * stage by total play time: GS1-6 (first 30 min), Alters (next 8 h), LEGEND after;
  * free rolls per stage (today vs after), the one-time STARTER rolls after GS1, daily-quest +1 (after);
  * coins earned per stage and a coin roll bought when a kid has the coins and wants to roll;
  * HABIT = rolls_done / (rolls_done + K): kids who have rolled more open Genetics more and want more rolls;
  * the only Robux buy point: the GET ROLLS / DnaNeed card on the Genetics screen at 0 rolls
    (packs 99 = 1, 249 = 3, and after: 699 = 10). A would-be payer buys when the card shows (impulse) and the pack
    is worth it to them (wtp * value >= price); the biggest pack they'd pay for.
Two forces fight: more free rolls = more habit (more Genetics visits, more 0-roll moments of need) vs more free rolls =
fewer 0-roll moments (substitution). K sets how strong habit is; it is the big unknown, so every result is given for
weak / mid / strong habit.
usage: python gene_rework_revenue_sim.py            (calibration + today vs after + coin price sweep)
"""
import math, random, statistics

DAYS, RUNS = 30, 16
TARGET_DAU = 1314                      # 4-8 Dec average (Creator Hub)
RET = {1: 0.20, 7: 0.06, 30: 0.02}     # benchmark-ish for this game's size; only shapes the stage mix
MIN_PER_DAY = 28                       # median minutes per DAU (lognormal sigma 0.7)

def ret_curve():
    # power-law through D1/D7/D30: r(d) = a * d^-b
    b = math.log(RET[1] / RET[30]) / math.log(30)
    return [1.0] + [RET[1] * d ** -b for d in range(1, DAYS + 1)]

R = ret_curve()
NEW_PER_DAY = round(TARGET_DAU / sum(R[:DAYS]))

TODAY = dict(name="today", starter=1, gs_per_h=12, alter_per_h=0.8, legend_per_h=0.3, daily_quest=0,
             coin_price=25000, packs=[(99, 1, 1.0), (249, 3, 1.15)])
AFTER = dict(name="after", starter=5, gs_per_h=12, alter_per_h=2.1, legend_per_h=1.7, daily_quest=1,
             coin_price=8000, packs=[(99, 1, 1.0), (249, 3, 1.15), (699, 10, 1.35)])
COIN_PER_MIN = {"gs": 60, "alter": 250, "legend": 380}

# behaviour knobs (calibrated below to today's data; the same knobs are used for "after")
BASE = dict(payer=0.05, wtp_med=120, wtp_sig=1.0, impulse=0.13, visit_base=0.03, visit_habit=0.35,
            want0=0.04, want_habit=0.2, coin_frac=0.55)

def stage(mins):
    return "gs" if mins < 30 else ("alter" if mins < 510 else "legend")

def sim(cfg, K, knobs, seed):
    rng = random.Random(seed)
    k = knobs
    players = []
    robux = 0; offers = 0; coin_rolls = 0; paid_rolls = 0; free_rolls = 0; rolls_done_all = 0; dau = 0
    for day in range(DAYS):
        for _ in range(NEW_PER_DAY):
            players.append(dict(born=day, mins=0.0, rolls=0, done=0, coins=0.0, got_starter=False,
                                wtp=(rng.lognormvariate(math.log(k["wtp_med"]), k["wtp_sig"]) if rng.random() < k["payer"] else 0.0)))
        for p in players:
            age = day - p["born"]
            if age > 0 and rng.random() > R[age]:
                continue
            dau += 1 if day >= DAYS - 5 else 0
            today_min = rng.lognormvariate(math.log(MIN_PER_DAY), 0.7)
            if cfg["daily_quest"] and today_min > 20 and rng.random() < 0.5:
                p["rolls"] += 1; free_rolls += 1 if day >= DAYS - 5 else 0
            t = 0.0
            while t < today_min:
                step = min(10.0, today_min - t); t += step
                st = stage(p["mins"]); p["mins"] += step
                if st != "gs" and not p["got_starter"]:
                    p["got_starter"] = True; p["rolls"] += cfg["starter"]; free_rolls += cfg["starter"] if day >= DAYS - 5 else 0
                rate = {"gs": cfg["gs_per_h"], "alter": cfg["alter_per_h"], "legend": cfg["legend_per_h"]}[st]
                n = sum(1 for _ in range(int(rate * step / 60 * 4) + 1) if rng.random() < (rate * step / 60) / (int(rate * step / 60 * 4) + 1))
                p["rolls"] += n; free_rolls += n if day >= DAYS - 5 else 0
                p["coins"] += COIN_PER_MIN[st] * step
                habit = p["done"] / (p["done"] + K)
                # coin roll: a kid who wants to roll spends part of the coins on it
                if p["coins"] * k["coin_frac"] >= cfg["coin_price"] and rng.random() < 0.15 + 0.6 * habit:
                    p["coins"] -= cfg["coin_price"]; p["rolls"] += 1; coin_rolls += 1 if day >= DAYS - 5 else 0
                if st == "gs":
                    continue  # Genetics opens after GS1 (the first roll moment)
                if p["rolls"] > 0:
                    if rng.random() < k["visit_base"] + k["visit_habit"] * habit + (0.5 if p["done"] == 0 else 0):
                        rolls_done_all += p["rolls"] if day >= DAYS - 5 else 0
                        p["done"] += p["rolls"]; p["rolls"] = 0
                        # just rolled to 0: the moment of need, if the kid still wants more
                        if rng.random() < k["want0"] + k["want_habit"] * habit:
                            offers += 1 if day >= DAYS - 5 else 0
                            if p["wtp"] > 0 and rng.random() < k["impulse"]:
                                best = None
                                for price, nrolls, val in cfg["packs"]:
                                    if p["wtp"] * val >= price:
                                        best = (price, nrolls)
                                if best:
                                    robux += best[0] if day >= DAYS - 5 else 0
                                    paid_rolls += best[1] if day >= DAYS - 5 else 0
                                    p["rolls"] += best[1]
                                    p["wtp"] *= 0.8  # a bit less keen after each buy
    d = 5
    return dict(robux_day=robux / d, offers_day=offers / d, coin_rolls_day=coin_rolls / d, paid_rolls_day=paid_rolls / d,
                free_rolls_day=free_rolls / d, rolls_day=rolls_done_all / d, dau=dau / d)

def many(cfg, K, knobs):
    res = [sim(cfg, K, knobs, s) for s in range(RUNS)]
    out = {}
    for key in res[0]:
        vals = sorted(r[key] for r in res)
        out[key] = (statistics.median(vals), vals[int(0.1 * len(vals))], vals[int(0.9 * len(vals)) - 1])
    return out

def fmt(o, key):
    m, lo, hi = o[key]
    return f"{m:7.1f} ({lo:.0f}-{hi:.0f})"

if __name__ == "__main__":
    print(f"new players/day {NEW_PER_DAY} -> steady DAU ~{TARGET_DAU}")
    print("\n== calibration (today, mid habit K=10) ==")
    o = many(TODAY, 10, BASE)
    for key in ["dau", "robux_day", "offers_day", "coin_rolls_day", "paid_rolls_day", "free_rolls_day", "rolls_day"]:
        print(f"  {key:16s} {fmt(o, key)}")
    print("  targets at 1,314 DAU: DNA R$/day ~17-35; DnaNeed offers ~25-35/day; coin tokens ~15-20/day")
    print("\n== today vs after (DNA Robux/day, median (p10-p90)) ==")
    rows = []
    for label, K in [("weak habit K=30", 30), ("mid habit K=10", 10), ("strong habit K=4", 4)]:
        t = many(TODAY, K, BASE); a = many(AFTER, K, BASE)
        rows.append((label, t, a))
        print(f"  {label:18s} today {fmt(t, 'robux_day')}  after {fmt(a, 'robux_day')}  | offers {t['offers_day'][0]:.0f} -> {a['offers_day'][0]:.0f}"
              f" | rolls/day {t['rolls_day'][0]:.0f} -> {a['rolls_day'][0]:.0f} | coin rolls {t['coin_rolls_day'][0]:.0f} -> {a['coin_rolls_day'][0]:.0f}"
              f" | paid rolls {t['paid_rolls_day'][0]:.0f} -> {a['paid_rolls_day'][0]:.0f}")
    print("\n== coin roll price sweep (after, everything else the same) ==")
    for K in (30, 10, 4):
        line = []
        for price in (8000, 12000, 16000, 25000):
            a = many(dict(AFTER, coin_price=price), K, BASE)
            line.append(f"{price//1000}k: {a['robux_day'][0]:5.1f}")
        print(f"  K={K:2d}  " + "   ".join(line))
    print("\n== offer-only check: today's free supply + the 10-pack (no other change) ==")
    for K in (30, 10, 4):
        a = many(dict(TODAY, packs=AFTER["packs"]), K, BASE)
        print(f"  K={K:2d}  R$/day {fmt(a, 'robux_day')}")
