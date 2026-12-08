"""Christmas Pass pace (9 Dec 2026, payer-conversion): points a player earns per minute from the 4 rolling quests
(Config/XmasPass), candy canes (1 point / 10 canes, ~5.2 canes a lifting minute: winter_lifts_economy.py) and the daily
challenge (+50). Used to set the level costs so a DAILY ~20 min player finishes 40 levels around day 22 of 28 (the free
row without paying), a regular (15 min every other day) reaches ~20 and a casual (3 short visits) ~6-8.
Guesses: ~35 reps a lifting minute (0.4 s cooldown, stamina rests, walking), a player trains one muscle group ~5 min then
switches, LIFT-OFF every ~20 min (joins half), arm wrestle win every ~15 min, posing show every ~20 min.
"""
import random

TIERS = {"Easy": (5, 40), "Medium": (12, 34), "Hard": (25, 20), "Extreme": (50, 6)}
Q = [("reps", "Easy", 40), ("canes", "Easy", 15), ("groupReps", "Easy", 30), ("groups", "Easy", 2),
     ("reps", "Medium", 150), ("groupReps", "Medium", 90), ("canes", "Medium", 50), ("armWins", "Medium", 1),
     ("reps", "Hard", 350), ("groups", "Hard", 4), ("liftOff", "Hard", 1), ("canes", "Hard", 120), ("posing", "Hard", 1),
     ("reps", "Extreme", 700), ("liftOffTop3", "Extreme", 1), ("armWins", "Extreme", 3)]
GROUPS = 6


def pick(rng):
    w = [TIERS[t][1] / sum(1 for q in Q if q[1] == t) for _, t, _ in Q]
    q = rng.choices(Q, weights=w)[0]
    return {"kind": q[0], "tier": q[1], "n": q[2], "have": 0, "group": rng.randrange(GROUPS), "seen": set(), "age": 0}


def session(rng, minutes, slots, daily_left):
    pts = 0.0
    group = rng.randrange(GROUPS)
    swap_at = 0
    for minute in range(minutes):
        if minute % 5 == 0 and minute: group = rng.randrange(GROUPS)
        # a kid with a group quest goes to that group half the time
        gq = [s for s in slots if s["kind"] == "groupReps"]
        if gq and rng.random() < 0.5: group = gq[0]["group"]
        reps = rng.randint(25, 45)
        canes = 5.2 * reps / 35
        pts += canes * 0.1
        ev = {"reps": reps, "canes": canes, "armWins": 1 if rng.random() < 1 / 15 else 0,
              "liftOff": 1 if rng.random() < 0.5 / 20 else 0, "posing": 1 if rng.random() < 0.3 / 20 else 0}
        ev["liftOffTop3"] = 1 if ev["liftOff"] and rng.random() < 0.3 else 0
        for i, s in enumerate(slots):
            s["age"] += 1
            k = s["kind"]
            if k == "groupReps":
                s["have"] += reps if s["group"] == group else 0
            elif k == "groups":
                s["seen"].add(group); s["have"] = len(s["seen"])
            else:
                s["have"] += ev.get(k, 0)
            if s["have"] >= s["n"]:
                pts += TIERS[s["tier"]][0]
                slots[i] = pick(rng)
        # swap the slowest stuck quest when the free swap is ready
        if minute >= swap_at:
            stuck = [i for i, s in enumerate(slots) if s["kind"] in ("liftOff", "liftOffTop3", "posing", "armWins") and s["age"] > 6]
            if stuck:
                slots[stuck[0]] = pick(rng); swap_at = minute + 10
        if daily_left[0] > 0:
            daily_left[0] -= reps
            if daily_left[0] <= 0: pts += 50
    return pts


def player(rng, days, minutes, every=1):
    slots = [pick(rng) for _ in range(4)]
    total = 0.0
    per_day = []
    for d in range(days):
        if d % every == 0:
            total += session(rng, minutes, slots, [150])
        per_day.append(total)
    return per_day


if __name__ == "__main__":
    rng = random.Random(3)
    for label, days, minutes, every in (("daily 20 min", 28, 20, 1), ("every other day 15 min", 28, 15, 2), ("casual 3 x 9 min", 3, 9, 1)):
        runs = [player(rng, days, minutes, every) for _ in range(300)]
        avg = [sum(r[d] for r in runs) / len(runs) for d in range(days)]
        print(f"{label:26} points by end {avg[-1]:7.0f}  per active day {avg[-1] / ((days + every - 1) // every):6.0f}")
