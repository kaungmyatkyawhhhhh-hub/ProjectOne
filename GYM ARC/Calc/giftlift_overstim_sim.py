# Overstimulated-kid sim: GYM ARC Gift Lift round (10 Dec). Estimated weights (skill table); a model, not a test.
import random
W = dict(modal=2, card=1.5, banner=1, toast=0.5, flash=1)
def round_events(v, first, other):
    """(t_start, dur, weight, region, key, words, sting) for one round, t=0 = join opens. `other` = an unrelated toast lands."""
    intro = v >= 1 and (first or v == 1)                                # intro: v1 every round, v2+ first round only
    b0 = 6.2 if (intro and v >= 4) else 0                               # v4: the banner waits for the intro
    e = [(b0, 30 - b0, W['banner'], 'top', True, 6 if v < 4 else 4, 1)] # MEGA GIFT LIFT IN 0:30 + GO, Whoosh
    if intro:
        if v < 4: e += [(0.5, 5.5, W['modal'], 'full', True, 14, 0)]    # letterbox + 4 captions (~14 words)
        else:                                                           # v4: letterbox (no key) + 3 two-word captions, 2 s each
            e += [(0.2, 6, W['banner'], 'full', False, 0, 0)]
            e += [(0.2 + 2 * i, 2, 0, 'cap', True, 2, 0) for i in range(3)]
        if v < 3: e += [(0.5, 2, W['flash'], 'full', False, 0, 0)]      # v3: no white flash in the intro cut
    lift_end = 45 if v >= 5 else 60                                     # v5: the panel + LIFT! go when the present bursts (75)
    e += [(30, lift_end, W['banner'], 'top2', True, 5, 1)]              # bar + timer panel, LevelUp sting
    e += [(30, lift_end, W['card'] * 0.5, 'btn', True, 1, 0)]           # LIFT! button
    e += [(75, 0.3, W['flash'], 'full', False, 0, 2)]                   # burst flash + boom/bells
    t0 = 75.8 if v >= 5 else 75                                         # v5: the result toast waits for the flash
    e += [(t0, 6, W['toast'], 'toast', True, 9 if v < 4 else 2, 1)]     # GIFT LIFTED! (v4: the key is the 2-word title; the sub is extra)
    if other is not None: e += [(other, 4, W['toast'], 'toast', False, 6, 1)]
    return e
def kid(v):
    age = random.choice([6, 7, 7, 8, 9, 10, 11])
    slots = 2 if age <= 6 else 3 if age <= 9 else 3.5
    wps = 1.5 + (age - 7) * 0.5
    tot = dict(over=0, missed=0, keys=0, coll=0, noise=0)
    for rnd in range(3):
        other = random.uniform(0, 90) if random.random() < 0.5 else None
        ev = round_events(v, rnd == 0, other)
        t = 0
        while t < 90:
            load = sum(w for s, d, w, *_ in ev if s <= t < s + d)
            if load > slots: tot['over'] += 0.1
            t += 0.1
        for s, d, w, reg, key, words, st in ev:
            if not key: continue
            tot['keys'] += 1
            need = words / max(wps, 0.8) + 0.5
            peak = sum(w2 for s2, d2, w2, *_ in ev if s2 <= s + 0.2 < s2 + d2)
            if d < need or peak > slots + 0.5: tot['missed'] += 1
        regs = [(s, d, reg) for s, d, w, reg, *_ in ev]
        for i, a in enumerate(regs):
            for b in regs[i + 1:]:
                if a[2] == b[2] and a[0] < b[0] + b[1] and b[0] < a[0] + a[1]: tot['coll'] += 1
    return age, tot
for v, name in [(0, 'v0 live (no intro)'), (1, 'v1 intro every round'), (2, 'v2 intro 1st round/session'), (3, 'v3 + no flash in intro'), (4, 'v4 + banner after intro, 2-word caps'), (5, 'v5 + HUD off at burst, toast +0.8 s')]:
    random.seed(1); agg = dict(over=0, missed=0, keys=0, coll=0); n = 2000; m7 = [0, 0]
    for _ in range(n):
        age, t = kid(v)
        for k in agg: agg[k] += t[k]
        if age <= 7: m7[0] += t['missed']; m7[1] += t['keys']
    print(f"{name:34s} overload s/30min={agg['over']/n:5.1f}  KEY missed={100*agg['missed']/agg['keys']:4.1f}%  age<=7 missed={100*m7[0]/max(m7[1],1):4.1f}%  collisions/kid={agg['coll']/n:.2f}")
