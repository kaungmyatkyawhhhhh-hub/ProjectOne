"""GYM ARC tutorial check, 16 Dec 2026 (owner: "fix everything ... simple, not rushed, not long, no confusion after").
Two kid sims on the step list, logic only (no Play test):
  1. IMPATIENT KID (same mechanics and calibration as tutorialsim_gymarc.py: P, AUTO_RATE, lognormal patience, median 11 s)
  2. OVERSTIMULATED KID: for every second, how many things ask for the kid's eyes at once (lines, cards, popups, arrows,
     banners); a message that lands while 3+ others are up is MISSED. Goal: never more than 2 at once, 0 missed.
Kids start blind: they only get what is on screen (the step's line, the arrow, the GO button). A heuristic model, not real
kids; the real check is the onboarding funnel after the update. Run: python tutorial16dec_kidsim.py
"""
import random, math, statistics as st
P = dict(watch=0.1, tap=0.03, drag=0.4, rew=6.0)
DRAG_AFTER = 6.0

def timeline(V):
    """(t, kind, length/size, label, own, screen_items) kinds: watch / tap / reward / find (unclear what to do)"""
    ev = []; t = 0.6
    ev.append((t, "watch", 5.0, "intro cutscene (skippable after 1 s)", False, 1)); t += 5.0
    if V["start_far"]:
        # live: start on the pit rail by Magnus, facing a wall 28 studs away; the bench is 108 studs' walk: GO button
        ev.append((t, "find", V["far_find"], "where is the bench? (GO TO FLAT BENCH, Magnus taunt bubble)", False, 3)); t += V["far_find"]
        ev.append((t, "watch", 1.5, "GO: fade to the bench", False, 1)); t += 1.5
    ev.append((t, "tap", 1.0, "TRAIN (in front of the bench)", True, 2)); t += 1.0
    ev.append((t, "tap", 0.7, "tap to lift: first rep", True, 2)); t += 0.7
    ev.append((t, "reward", 2.5, "FIRST REP! +100 coins", True, 2))
    ev.append((t, "tap", 4 * 0.7, "4 more reps (rep card)", True, 2)); t += 4 * 0.7
    ev.append((t, "tap", 9.0, "heavier plates: Change Weight, a pair, Done, one rep (one arrow at a time)", True, 2))
    ev.append((t + 9.0, "reward", 3.0, "first bench PR: heavier plates + 500 coins", True, 2)); t += 9.0
    ev.append((t, "tap", 1.0, "leave the bench", True, 1)); t += 1.0
    # GROWTH SPURT 1: the strip says "Tap to train legs"; GO TRAIN for each group short; reps (GS1 ~2:30 in the pacing sim)
    for g in ("legs", "core", "back", "chest top-up"):
        ev.append((t, "tap", 1.5, f"GO TRAIN {g}", True, 2)); t += 1.5
        ev.append((t + 0.5, "reward", 1.2, f"new machine: {g}", True, 2))
        ev.append((t, "tap", 24.0, f"{g} reps", True, 2))
        for j in (8, 16): ev.append((t + j, "reward", 0.8, "Growth bar step", True, 2))
        t += 24.0
        ev.append((t, "reward", 0.8, f"{g} FULL", True, 2))
    ev.append((t, "reward", 2.0, "GROWTH SPURT READY", True, 2)); t += 1.5
    ev.append((t, "tap", 1.0, "TAP TO GROW", True, 1)); t += 1.0
    ev.append((t, "watch", 4.0, "GROW transform", False, 1))
    ev.append((t + 3, "reward", 4.0, "you grew TALLER", True, 1)); t += 4.0
    if V["shop_ned"]:
        # NEW: one step line + one arrow + one GO each; the line waits for the grow FX to end (waitGrow)
        ev.append((t, "tap", 2.0, "Buy the POWER BAR: GO TO SHOP", True, 2)); t += 2.0
        ev.append((t, "watch", 1.5, "GO: to Coach Dex, his shop opens on PLATES", False, 1)); t += 1.5
        ev.append((t, "tap", 3.0, "tap BUY on the POWER BAR", True, 1)); t += 3.0
        ev.append((t, "reward", 4.0, "NEW BAR: faster reps (a new thing)", True, 1))
        ev.append((t, "tap", 2.0, "Beat NOODLE NED: GO TO NED", True, 2)); t += 2.0
        ev.append((t, "watch", 1.5, "GO: in front of Ned", False, 1)); t += 1.5
        ev.append((t, "tap", 1.0, "hold LIFT-OFF", True, 2)); t += 1.0
        ev.append((t, "reward", 4.0, "BEAT NOODLE NED! +250 coins, server banner", True, 2)); t += 2.0
        ev.append((t, "tap", 2.0, "goal card: TODAY'S WORKOUT - Beat Benny [GO TO BENNY] + arrow at it", True, 2)); t += 2.0
    else:
        # live: the tutorial ends quietly at the grow; the goal card appears in the right column, the NextStep line points at it
        ev.append((t, "find", V["end_find"], "what now? (goal card: Buy the POWER BAR, GO TO PLATE SHOP)", False, 3)); t += V["end_find"]
        ev.append((t, "watch", 1.5, "GO: to the plate shop", False, 1)); t += 1.5
        ev.append((t, "tap", 3.0, "find the POWER BAR in the shop and buy it", True, 1)); t += 3.0
        ev.append((t, "reward", 4.0, "NEW BAR", True, 1))
        ev.append((t, "tap", 2.0, "goal card: Beat Benny", True, 2)); t += 2.0
    ev.append((t, "tap", 300, "Benny / workout goals (the goal card)", True, 2))
    return ev

def kid_run(V, rng, patience):
    ev = timeline(V)
    # a "find" stretch ends early for kids who spot the GO / card quickly
    out = []
    for e in ev:
        if e[1] == "find":
            n = 0.0
            while n < e[2] and rng.random() > V.get("find_rate", 0.25): n += 1
            shift = e[2] - n
            out.append((e[0], "find", n, e[3], e[4], e[5]))
            ev = [(x[0] - shift if x[0] > e[0] else x[0], *x[1:]) for x in ev]
        else:
            out.append(e)
    ev = sorted(out, key=lambda e: e[0])
    rewards = [e for e in ev if e[1] == "reward"]
    bored = had = watched = 0.0; t = 0.0; tick = 0.5; ri = 0; dead = deadest = 0.0
    while t < 300:
        kind = None
        for e in ev:
            if e[1] in ("watch", "tap", "find") and e[0] <= t < e[0] + e[2]: kind = e[1]
        watched = watched + tick if kind == "watch" else 0.0
        rate = {"watch": P["watch"], "tap": P["tap"], "find": 1.0, None: 1.0}[kind]
        if kind == "watch" and watched > DRAG_AFTER: rate = P["drag"]
        bored += rate * tick
        dead = dead + tick if kind in ("find", None) else 0; deadest = max(deadest, dead)
        while ri < len(rewards) and rewards[ri][0] <= t:
            if rng.random() < 0.85:
                bored = max(0.0, bored - rewards[ri][2] * P["rew"] / (1 + 0.15 * had)); had += 1
            ri += 1
        if bored > patience: return t, deadest
        t += tick
    return 300, deadest

def run(V, n=3000, med=11, seed=7):
    rng = random.Random(seed); stays = {k: 0 for k in (15, 30, 60, 120, 180, 300)}; dead = []
    for _ in range(n):
        q, d = kid_run(V, rng, rng.lognormvariate(math.log(med), 0.45)); dead.append(d)
        for k in stays:
            if q >= k: stays[k] += 1
    return {k: 100 * v / n for k, v in stays.items()}, st.median(dead)

def overload(V):
    """worst number of things on screen at once, and messages that land while 3+ are up (missed)"""
    worst, missed = 0, []
    for e in timeline(V):
        if e[5] > worst: worst = e[5]
        if e[5] >= 3: missed.append(e[3])
    return worst, missed

VERS = [
    ("A  live (start on the pit rail by Magnus; tutorial ends at the grow, the card takes over)", dict(start_far=True, far_find=8, shop_ned=False, end_find=12)),
    ("B  + start in front of the starter Flat Bench (TRAIN, no walk)", dict(start_far=False, shop_ned=False, end_find=12)),
    ("C  + 2 doing-steps after the grow: buy the POWER BAR, beat NOODLE NED; then the card", dict(start_far=False, shop_ned=True)),
]

if __name__ == "__main__":
    print(f"{'version (cumulative)':92} {'15s':>5} {'30s':>5} {'60s':>5} {'2m':>5} {'3m':>5} {'5m':>5}  dead")
    for name, V in VERS:
        s, d = run(V)
        print(f"{name:92} " + " ".join(f"{s[k]:4.0f}%" for k in (15, 30, 60, 120, 180, 300)) + f"  {d:3.0f} s")
    print("\nsensitivity: patience median, 3 min / 5 min (A live vs C new)")
    for med in (7, 11, 16):
        a, _ = run(VERS[0][1], med=med); c, _ = run(VERS[-1][1], med=med)
        print(f"  patience {med:2d} s: A {a[180]:3.0f}/{a[300]:3.0f}%   C {c[180]:3.0f}/{c[300]:3.0f}%")
    print("\noverstimulated kid: most things on screen at once / messages missed (3+ up)")
    for name, V in VERS:
        w, m = overload(V)
        print(f"  {name[:2]}: worst {w}, missed {len(m)} {m}")
