"""Overstimulated-kid sim (lean, one pass): GYM ARC North Star lifting VFX, v1 (8 Dec) vs v2 (15 Dec).
A 10-rep set (a rep every 1.2 s, one CRITICAL on rep 6), then the set end. 2,000 kids, ages 5-12.
Weights (skill): flash/shake = 1 for 0.3 s, a sting = 0.5, a moving effect = 0.5 while it lasts, a big centre effect = 1.5.
The game's own per-rep HUD (gain popup 0.5, rep muscle flash 1 for 0.3 s) is in both versions.
Emitters read from Studio source 15 Dec (LiftKits.NorthStar, LiftFX, NorthStarFX, PolarisCompass, DragonAura).
Estimated weights: a model, not a kid. The real check is watching a recording."""
import random

REP_GAP, REPS, CRIT_REP = 1.2, 10, 6

def events(version):
    ev = []  # (start, dur, weight, is_flash, is_sting)
    for r in range(1, REPS + 1):
        t = r * REP_GAP
        ev.append((t, 0.9, 0.5, False, False))  # HUD gain popup (both)
        ev.append((t, 0.3, 1.0, True, False))   # rep muscle flash (both)
        crit = r == CRIT_REP
        if version == 1:
            if crit:
                ev += [(t, 0.5, 1.5, True, True), (t, 0.55, 1.0, True, False),  # star flash + flare card
                       (t, 0.7, 0.5, False, False), (t + 0.12, 0.7, 0.5, False, False),  # 2 rings
                       (t, 0.6, 0.5, False, False), (t, 0.8, 1.0, False, False),  # 16 sparks, crack+spikes+bits
                       (t, 0.8, 1.5, True, True)]  # dragon rears + roar flash
            else:
                ev += [(t, 0.32, 1.0, True, False), (t, 0.35, 1.0, True, False),  # star flash, flare
                       (t, 0.45, 0.5, False, False), (t, 0.6, 0.5, False, False),  # ring, 6 sparks
                       (t, 0.6, 1.0, True, False), (t, 0.3, 0.0, False, True)]   # serpent surge flash, rep sound
            # compass UNLEASH every 2.5 s while lifting (flash + streak + ring + shards)
        else:
            if crit:
                ev += [(t, 0.7, 1.0, False, True), (t, 0.3, 1.0, True, False)]  # release: rings+bloom+8 sparks, light flash
            else:
                ev += [(t, 0.25, 0.5, False, False), (t, 0.0, 0.0, False, True)]  # thin floor ring; rep sound
    if version == 1:
        t = REP_GAP + 0.4
        while t < REPS * REP_GAP + 1.5:
            ev.append((t, 0.6, 1.0, True, False))
            t += 2.5
        ev.append((REPS * REP_GAP + 0.1, 1.0, 1.5, False, True))  # set end: emblem pop + summary card
        ev.append((0, REPS * REP_GAP + 2, 1.0, False, False))  # always-on: hand trails, spiral, 22 sparks/s, vortexes
    else:
        ev.append((REPS * REP_GAP + 0.1, 0.7, 1.0, False, True))  # release (no emblem) + summary card weight below
        ev.append((REPS * REP_GAP + 0.1, 1.0, 1.0, False, False))  # set summary card (game, both)
        ev.append((0, REPS * REP_GAP + 2, 0.25, False, False))  # always-on: 5 glints/s + compass idle
    if version == 1:
        ev.append((REPS * REP_GAP + 0.1, 1.0, 1.0, False, False))  # set summary card
    return ev

def run(version, kids=2000, seed=1):
    rnd = random.Random(seed)
    ev = events(version)
    end = REPS * REP_GAP + 2.5
    dt = 0.05
    over, flashfail, noise = [], 0, 0
    # flashes per 1 s window and stings per 2 s window are the same for every kid
    flashes = [s for s, d, w, f, st in ev if f]
    stings = [s for s, d, w, f, st in ev if st]
    worst_flash = max(sum(1 for f in flashes if a <= f < a + 1) for a in [x * dt for x in range(int(end / dt))])
    worst_sting = max(sum(1 for f in stings if a <= f < a + 2) for a in [x * dt for x in range(int(end / dt))])
    for _ in range(kids):
        age = rnd.randint(5, 12)
        slots = 2 if age <= 6 else 3 if age <= 9 else 3.5
        o, run_len = 0.0, 0.0
        t = 0.0
        while t < end:
            load = sum(w for s, d, w, f, st in ev if s <= t < s + max(d, 0.05))
            if load > slots:
                run_len += dt
            else:
                if run_len >= 0.5:
                    o += run_len
                run_len = 0
            t += dt
        if run_len >= 0.5:
            o += run_len
        over.append(o)
    over.sort()
    return {
        "overload_s_per_set_median": round(over[len(over) // 2], 1),
        "overload_s_per_set_age5_6_worst": round(over[-1], 1),
        "max_flashes_in_1s": worst_flash,
        "flash_fail": worst_flash > 3,
        "max_stings_in_2s": worst_sting,
        "noise_fail": worst_sting > 3,
    }

if __name__ == "__main__":
    for v in (1, 2):
        print(f"v{v}", run(v))
