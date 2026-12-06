"""GYM ARC payer-conversion build (7 Dec 2026): overstimulated + impatient kid check of the NEW on-screen things.
Kids start blind: they only get the on-screen text. 2,000 kids per version, ages 6-12.
Moments modelled (times from the 5 Dec fresh playtest: GS1 3.5 min, GS2 ~10, GS3 ~18.4; free rolls at 10 / 20 min):
  - Growth Spurt 2 celebration (KEY, centre card 1.5, ~6 s) -> READY TO GROW / GO TRAIN line (KEY, banner 1)
  - playtime gift toast at 10 min (0.5), free trainer roll chip (0.5)
  - NEW: Starter Pack side card (right side, weight 1, 12 s), text "STARTER PACK / New player deal / R$ 29".
    Its code waits: no moment on, no top card, no other offer, no coach talk, 3 s of free screen, 2 min after a GROW.
  - NEW (only buyers): first-buy reward toast "FIRST BUY BONUS! +2 free trainer rolls and the SUPPORTER title" 2.5 s after
    the purchase's "Thank you" note and the Starter items flying (the Starter's own reward note, centre 1.5).
Version A = the card shows the moment it is allowed by GS/minutes only (no waiting rules) - what a naive build would do.
Version B = with the live waiting rules (what was built).
"""
import random

WORDS = {"gs2": 9, "ready": 8, "starter": 6, "gift": 5, "roll": 4, "thanks": 10, "bonus": 6}
KEY = {"gs2", "ready", "thanks", "bonus"}


def slots(age):
    return 2 if age <= 6 else 3 if age <= 9 else 3.5


def timeline(rng, waiting, buyer):
    """elements: (name, start, dur, weight, region)"""
    t_gs2 = 600 + rng.uniform(-120, 180)
    els = [("gs2", t_gs2, 6, 1.5, "centre"), ("ready", t_gs2 + 6.5, 8, 1.0, "top")]
    gift = 600.0
    els += [("gift", gift, 4, 0.5, "toast"), ("roll", gift + 0.5, 5, 0.5, "corner")]
    # starter card earliest: GS2 reached AND 8 min of play
    earliest = max(t_gs2, 480)
    if waiting:
        busy = [(s, s + d) for n, s, d, w, r in els if n in ("gs2", "ready", "gift")]
        t = earliest
        free_since = None
        while True:
            # also 2 min after a GROW: the GS2 celebration ends with a GROW tap ~t_gs2+20 for most kids
            grow_block = t_gs2 + 20 + 120 if rng.random() < 0.0 else 0  # GROW is spurt 3+ in this flow; GS2 is no GROW
            b = any(s <= t <= e for s, e in busy) or t < grow_block
            if b:
                free_since = None
            else:
                free_since = free_since if free_since is not None else t
                if t - free_since >= 3:
                    break
            t += 0.5
        start = t
    else:
        start = earliest
    if buyer:
        tap = start + rng.uniform(3, 10)
        els.append(("starter", start, tap - start, 1.0, "right"))  # the card hides when the deal window opens
        tb = tap + 6  # opens the pack window, buys (Roblox prompt ~6 s)
        els.append(("thanks", tb, 4, 1.5, "centre"))
        if waiting == 2:   # built: the bonus waits for the thank-you note + 1.5 s, shows 6 s
            els.append(("bonus", tb + 5.5, 8, 1.0, "toast"))
        else:
            els.append(("bonus", tb + 2.5, 5, 1.0, "toast"))
    else:
        els.append(("starter", start, 12, 1.0, "right"))
    return els


def kid(rng, waiting):
    age = rng.randint(6, 12)
    wps = 1.5 + (age - 7) * 0.3 + rng.uniform(-0.3, 0.3)
    buyer = rng.random() < 0.05
    els = timeline(rng, waiting, buyer)
    cap = slots(age)
    over, missed, coll = 0.0, [], []
    t0 = min(s for _, s, _, _, _ in els)
    t1 = max(s + d for _, s, d, _, _ in els)
    t = t0
    while t <= t1:
        on = [e for e in els if e[1] <= t < e[1] + e[2]]
        if sum(e[3] for e in on) > cap:
            over += 0.1
        regions = {}
        for e in on:
            regions.setdefault(e[4], []).append(e[0])
        for r, names in regions.items():
            if len(names) > 1:
                coll.append(" x ".join(sorted(names)))
        t += 0.1
    for n, s, d, w, r in els:
        if n not in KEY:
            continue
        need = WORDS[n] / wps + 0.5
        # time it is readable: not during overload, not with a same-region element on top
        ok = 0.0
        tt = s
        while tt < s + d:
            on = [e for e in els if e[1] <= tt < e[1] + e[2]]
            if sum(e[3] for e in on) <= cap and not any(e[4] == r and e[0] != n for e in on):
                ok += 0.1
            tt += 0.1
        if ok < need:
            missed.append(n)
    return over, missed, coll, buyer


def run(waiting, n=2000, seed=3):
    rng = random.Random(seed)
    over = 0.0; miss = {}; keys = {}; colls = {}
    for _ in range(n):
        o, m, c, buyer = kid(rng, waiting)
        over += o
        for k in KEY:
            if k in ("thanks", "bonus") and not buyer:
                continue
            keys[k] = keys.get(k, 0) + 1
        for k in m:
            miss[k] = miss.get(k, 0) + 1
        for c1 in set(c):
            colls[c1] = colls.get(c1, 0) + 1
    print(f"{ {0:'A naive (no waiting)',1:'B card waits, bonus 2.5 s after buy',2:'C card waits + bonus waits for the thank-you'}[int(waiting)]}: overload {over / n:.2f} s per kid in this 10-min window")
    for k in sorted(keys):
        print(f"   KEY {k:7} missed {miss.get(k, 0) / keys[k]:6.1%}  (n={keys[k]})")
    for c1, cnt in sorted(colls.items(), key=lambda x: -x[1])[:5]:
        print(f"   collision {c1}: {cnt / n:.1%} of kids")


if __name__ == "__main__":
    run(False)
    run(True)
    run(2)
