"""WINTER LIFTS kid sims (6 Dec 2026): impatient kid + overstimulated kid on the event layer.

Impatient kid: a returning player who joins during the event and lifts. Boredom +1/s when no event
feedback, x0.6 while a visible bar fills, rewards cut boredom (habituation). Quits when boredom > patience.
We measure the event's own feedback only (the base game's rep juice is the same in every version):
stay % at 60/180/300/600 s and the longest stretch with no event feedback in the first 5 min.

Overstimulated kid: the event's screen elements on top of the normal lifting HUD (weight 3.0 base:
machine card + rep button + HUD). Elements: Mega Gift banner (1), Blizzard banner (1), cane fly (0.3),
golden cane pop (0.8), explainer modal (2), advent reveal (2), 'BLIZZARD!' flash (1 for 0.3 s), toasts (0.5).
Slots by age 7-9 = 3 + base allowance 3 (the HUD the kid already knows), so overload = sum of NEW weight > 3.
"""
import random, statistics

SEED = 7
random.seed(SEED)

def version(name, **kw):
    v = dict(name=name, reps_per_cane=60, first_lift_bonus=False, blizzard=False, golden=0.0, golden_bliz=0.0,
             blizz_banner_during_lift=True, explainer_on_machine=False, explainer=False, ring=False, stagger_lift=False,
             blizz_flash=True, merge_flies=False, first_card=False, goal=False)
    v.update(kw)
    return v

VERSIONS = [
    version("A live (1 cane / 60 reps, Mega Gift in yard)"),
    version("B 1 cane / 20 reps", reps_per_cane=20),
    version("C + Blizzard 3x every 10 min", reps_per_cane=20, blizzard=True),
    version("D + first-lift +5 pop", reps_per_cane=20, blizzard=True, first_lift_bonus=True),
    version("E + golden cane 1/25 (1/8 blizzard)", reps_per_cane=20, blizzard=True, first_lift_bonus=True, golden=1/25, golden_bliz=1/8),
    version("F + explainer once, off machine", reps_per_cane=20, blizzard=True, first_lift_bonus=True, golden=1/25, golden_bliz=1/8, explainer=True),
    version("H + cane ring fills on the XMAS tile each rep", reps_per_cane=20, blizzard=True, first_lift_bonus=True, golden=1/25, golden_bliz=1/8, explainer=True, ring=True),
    version("I H but 1 cane / 15 reps", reps_per_cane=15, blizzard=True, first_lift_bonus=True, golden=1/25, golden_bliz=1/8, explainer=True, ring=True),
    # (7 Dec, owner: blind noobs) the first cane teaches itself: a CANDY CANES! card on the first rep after the tutorial
    # (replaces the 10-calm-s explainer) + a candy box at the top with the goal "5 / 40 + Santa hat" and the cane bar
    version("J I + first-cane card + goal box (5/40 hat)", reps_per_cane=15, blizzard=True, first_lift_bonus=True, golden=1/25, golden_bliz=1/8,
            ring=True, first_card=True, goal=True, blizz_flash=False, merge_flies=True),
]

def impatient(v, kids=3000, T=600):
    stay = {60: 0, 180: 0, 300: 0, 600: 0}
    longest = []
    for _ in range(kids):
        patience = random.lognormvariate(3.4, 0.5)   # median ~30 s of NO event feedback (event layer on a game they already play)
        rate = random.uniform(0.7, 1.2)              # reps a second while lifting
        join = random.uniform(0, 600)                # where in the 10-min cycle they join
        bored, reps, last, gap_max, alive, had = 0.0, 0.0, 0.0, 0.0, True, 0
        quit_t = T
        for t in range(T):
            ct = (join + t) % 600
            bliz = v["blizzard"] and 300 <= ct < 360
            lift_round = 0 <= ct < 90                # Mega Gift banner + round (yard)
            mult = 3 if bliz else 1
            reward = 0.0
            if t == 3 and v["first_lift_bonus"]:
                reward += 3.0
            reps += rate * mult
            while reps >= v["reps_per_cane"]:
                reps -= v["reps_per_cane"]
                g = v["golden_bliz"] if bliz else v["golden"]
                reward += 2.5 if random.random() < g else 1.0
            if bliz and ct == 300:
                reward += 3.0
            if lift_round and ct == 0:
                reward += 1.5 if random.random() < 0.4 else 0.3   # 40% go to the yard
            if v["explainer"] and t == 20:
                reward += 1.5
            if v["first_card"] and t == 3:
                reward += 1.5
            if reward > 0:
                had += 1
                bored = max(0.0, bored - reward * 14 / (1 + 0.015 * had))
                gap_max = max(gap_max, t - last) if t < 300 else gap_max
                last = t
            else:
                bored += (0.6 if bliz else 1.0) * (0.55 if v['goal'] else 0.65 if v['ring'] else 1.0)
            if bored > patience:
                quit_t = t
                break
        if t < 300:
            gap_max = max(gap_max, min(t, 300) - last)
        for k in stay:
            if quit_t >= k:
                stay[k] += 1
        longest.append(gap_max)
    return {k: round(100 * n / kids) for k, n in stay.items()}, statistics.median(longest)

def overstim(v, kids=2000, T=600):
    over_s, missed_key, collisions = [], 0, {}
    key_total = 0
    for _ in range(kids):
        slots = random.choice([2.5, 3, 3, 3.5])
        join = random.uniform(0, 600)
        rate = random.uniform(0.7, 1.2)
        reps, onscreen, over = 0.0, [], 0
        for t10 in range(T * 10):
            t = t10 / 10
            ct = (join + t) % 600
            on_machine = (t % 120) < 100
            bliz = v["blizzard"] and 300 <= ct < 360
            onscreen = [e for e in onscreen if e[1] > t]
            def add(name, w, dur, key=False):
                nonlocal missed_key, key_total
                load = sum(e[2] for e in onscreen)
                if key:
                    key_total += 1
                    if load + w > slots:
                        missed_key += 1
                for e in onscreen:
                    if e[3] == "centre" and name in ("explainer", "advent"):
                        collisions[f"{name} x {e[0]}"] = collisions.get(f"{name} x {e[0]}", 0) + 1
                region = "centre" if name in ("explainer", "advent") else ("top" if "banner" in name else "side")
                if region == "top":
                    for e in onscreen:
                        if e[3] == "top":
                            collisions[f"{name} x {e[0]}"] = collisions.get(f"{name} x {e[0]}", 0) + 1
                onscreen.append((name, t + dur, w, region))
            if abs(ct - 0) < 0.05:
                add("megagift banner", 1, 90, key=True)
            if v["blizzard"] and abs(ct - 300) < 0.05:
                if v["blizz_flash"]:
                    add("blizzard flash", 1, 0.3)
                add("blizzard banner", 1, 60, key=True)
            if on_machine:
                reps += rate * 0.1 * (3 if bliz else 1)
                while reps >= v["reps_per_cane"]:
                    reps -= v["reps_per_cane"]
                    g = v["golden_bliz"] if bliz else v["golden"]
                    if random.random() < g:
                        add("golden pop", 0.8, 1.5)
                    elif not (v["merge_flies"] and any(e[0] == "cane fly" for e in onscreen)):
                        add("cane fly", 0.3, 0.8)
            if v["explainer"] and abs(t - 20) < 0.05:
                if v["explainer_on_machine"] or not on_machine:
                    add("explainer", 2, 8, key=True)
                else:
                    add("explainer", 2, 8, key=True) if False else None
            if v["first_card"] and abs(t - 3) < 0.05:
                add("explainer", 2, 4, key=True)   # the CANDY CANES! card (tap to continue, ~4 s)
            if abs(t - 200) < 0.05:
                add("advent toast", 0.5, 4)
            if sum(e[2] for e in onscreen) > slots:
                over += 1
        over_s.append(over / 10)
    top = sorted(collisions.items(), key=lambda x: -x[1])[:5]
    return statistics.mean(over_s), round(100 * missed_key / max(key_total, 1), 1), [(k, round(n / kids, 2)) for k, n in top]

if __name__ == "__main__":
    print("IMPATIENT KID (returning player, event layer only)")
    print(f"{'version':48} {'60s':>4} {'180s':>5} {'300s':>5} {'600s':>5} {'max gap 5min':>13}")
    for v in VERSIONS:
        s, gap = impatient(v)
        print(f"{v['name']:48} {s[60]:>4} {s[180]:>5} {s[300]:>5} {s[600]:>5} {gap:>12.0f}s")
    print()
    print("OVERSTIMULATED KID (10 min, ages 7-12)")
    OV = VERSIONS[-3:-2] + [
        version("G F + Blizzard banner waits for Mega Gift banner, no flash, merged cane flies", reps_per_cane=20, blizzard=True,
                first_lift_bonus=True, golden=1/25, golden_bliz=1/8, explainer=True, blizz_flash=False, merge_flies=True),
    ]
    OV.append(VERSIONS[-1])
    for v in OV:
        o, m, top = overstim(v)
        print(f"{v['name'][:60]:60} overload {o:5.1f}s/10min  KEY missed {m:4.1f}%  top collisions {top}")
