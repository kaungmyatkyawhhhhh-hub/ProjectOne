"""Overstimulated-kid sim, GYM ARC late save, first minutes after PLAY (9 Dec 2026, ui-polish).

Input = the REAL on-screen timelines logged in Studio Play (phone 844x390, FreshPlayer + admin late save):
  BEFORE = run 1 (gate only on the 3 first popups), AFTER = run 4 (+ FREE ROLL, tip, top cards, rank-up, guide, cap fix).
Each element: (name, start s, end s as logged, weight, KEY?, words, closable).
Closable cards stay until the kid closes them: read time + a tap (a kid never waits 60 s on BODY ALTER READY).
Weights (skill): modal/full card 2, big centre card 1.5, banner/arrow 1, toast 0.5.
"""
import random

BEFORE = [
    ("toast GIFT", 3.5, 4.8, 0.5, False, 5, False),
    ("FREE ROLL card", 5.1, 17.4, 1.0, False, 10, True),
    ("toast 1V1 COURT", 5.1, 6.3, 0.5, False, 8, False),
    ("toast BEEFINGTON", 6.7, 8.8, 0.5, False, 9, False),
    ("tip Open MENU + arrow", 19.6, 35.0, 1.0, True, 12, False),
    ("THE RUNWAY invite", 33.1, 36.9, 1.5, False, 14, True),
    ("BODY ALTER READY", 37.9, 101.4, 2.0, True, 9, True),
    ("RANK UP GYM RAT", 101.7, 104.8, 1.5, True, 4, False),
    ("toast COACH LOU LV", 103.0, 104.2, 0.5, False, 7, False),
    ("CANDY CANES!", 104.5, 200.0, 2.0, True, 30, True),
    # the worst moment (CANDY CANES left up, the gift's roll opened on top when its cap ran out)
    ("TRAINER ROLL", 321.9, 400.0, 2.0, True, 10, True),
    ("story Benny", 327.8, 328.7, 1.5, True, 4, False),
    ("Dex POSES box", 328.7, 368.5, 1.5, True, 9, True),
    ("CANDY CANES! (back)", 328.7, 400.0, 2.0, True, 30, True),
]
AFTER = [
    ("toast GIFT", 1.3, 2.9, 0.5, False, 5, False),
    ("FREE ROLL card", 3.2, 7.3, 1.0, False, 10, True),
    ("toast 1V1 COURT", 3.2, 4.5, 0.5, False, 8, False),
    ("toast +750 / FILL GROUPS", 4.8, 6.0, 0.5, True, 9, False),
    ("toast LANCE LATS", 6.3, 7.3, 0.5, False, 9, False),
    ("story Benny", 7.3, 10.7, 1.5, True, 4, False),
    ("toast CHAPTER 1", 11.0, 12.9, 0.5, True, 10, False),
    ("FREE ROLL card (back)", 11.0, 15.4, 1.0, False, 10, True),
    ("tip Open MENU + arrow", 17.7, 33.1, 1.0, True, 12, False),
    ("THE RUNWAY invite", 34.6, 64.8, 1.5, False, 14, True),
    ("toast COACH LOU LV", 66.4, 67.7, 0.5, False, 7, False),
    ("CANDY CANES!", 67.7, 200.0, 2.0, True, 30, True),
    # run 2/3 pieces after the fixes, placed after the canes card closes: alter alone, then the rank-up 1.5 s later
    ("BODY ALTER READY", 205.0, 300.0, 2.0, True, 9, True),
    ("RANK UP GYM RAT", 0, 0, 1.5, True, 4, False),  # placed by the queue below
]


def region(name, w):
    n = name.lower()
    if n.startswith("toast"):
        return "top"
    if "free roll" in n:
        return "bottom"
    if "tip" in n:
        return "left+top"
    if "runway" in n:
        return "top"
    return "centre"


def covers(a, b):
    """does element b hide / fight element a? a centre card covers everything; else same region"""
    ra, rb = region(*a), region(*b)
    if rb == "centre" and b[1] >= 1.5:
        return True
    return ra == rb or ("top" in ra and "top" in rb)


def kid_timeline(events, read_wps, rng, queued):
    """Closable cards end when the kid has read them (+ tap). In AFTER, gated popups start only 1.5 s after the
    previous gated popup ends (that is what the live gate did); BEFORE keeps the logged starts."""
    out = []
    last_gated_end = -99
    for name, s, e, w, key, words, closable in events:
        dur = e - s
        if closable:
            dur = min(dur, words / read_wps + 0.5 + rng.uniform(0.5, 2.0))
        if queued and w >= 1.0:
            if name.startswith("RANK UP"):
                s = last_gated_end + 1.5
                dur = 3.6
            s = max(s, last_gated_end + 1.5) if not name.startswith("arrow") else s
        out.append((name, s, s + dur, w, key, words))
        if queued and w >= 1.0 and not name.startswith("arrow"):
            last_gated_end = max(last_gated_end, s + dur)
    return out


def run(events, queued, n=2000, seed=7):
    rng = random.Random(seed)
    overload_s, missed, key_total, collisions = [], {}, {}, {}
    for _ in range(n):
        age = rng.choice([6, 7, 7, 8, 8, 9, 9, 10, 11, 12])
        slots = 2 if age <= 6 else 3 if age <= 9 else 3.5
        wps = {6: 1.0, 7: 1.5, 8: 1.8, 9: 2.2, 10: 3.0, 11: 3.2, 12: 3.5}[age] * rng.uniform(0.8, 1.2)
        tl = kid_timeline(events, wps, rng, queued)
        horizon = max(e for _, _, e, *_ in tl)
        t, dt, over = 0.0, 0.1, 0.0
        while t < min(horizon, 600):
            load = sum(w for _, s, e, w, *_ in tl if s <= t < e)
            if load > slots:
                over += dt
            t += dt
        overload_s.append(over)
        for name, s, e, w, key, words in tl:
            if not key:
                continue
            key_total[name] = key_total.get(name, 0) + 1
            need = words / wps + 0.5
            # covered or overloaded during its first `need` seconds, or gone before it could be read
            bad = (e - s) < need
            for n2, s2, e2, w2, *_ in tl:
                if n2 != name and s2 < s + need and e2 > s and covers((name, w), (n2, w2)):
                    bad = True
                    pair = name + " under " + n2
                    collisions[pair] = collisions.get(pair, 0) + 1
            if bad:
                missed[name] = missed.get(name, 0) + 1
    over_avg = sum(overload_s) / len(overload_s)
    miss_pct = {k: round(100 * missed.get(k, 0) / v) for k, v in key_total.items()}
    top = sorted(collisions.items(), key=lambda kv: -kv[1])[:5]
    return over_avg, miss_pct, [(k, round(100 * v / n)) for k, v in top]


if __name__ == "__main__":
    for label, ev, q in (("BEFORE (run 1)", BEFORE, False), ("AFTER (run 4 + fixes)", AFTER, True)):
        over, miss, top = run(ev, q)
        print(f"== {label}")
        print(f"  overload s (first ~10 min, per kid): {over:.1f}")
        print("  KEY missed %: " + ", ".join(f"{k} {v}%" for k, v in miss.items()))
        print("  top collisions (% of kids): " + "; ".join(f"{k} {v}%" for k, v in top))
