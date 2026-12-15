"""Set pay kid sim (15 Dec 2026, money-system; ChatGPT mechanics review 2, P0 economy).
Lifting still pays NO coins per rep (owner's Money v2). New: a FINISHED SET pays coins (valid reps x a per-rep value x a
load factor). Question: what per-rep value puts the first bar (POWER BAR 600) at 5-7 min and the first meaningful plate
(Silver, 10,000) at 10-15 min for a normal free player, with milestones / PRs / arm wins / optional chores as they are?

The kid (live numbers from Studio, 15 Dec v4032):
  * taps 0.8-1.3 reps/s while lifting; a set = 15-35 reps or until stamina runs out (GS0-1: ~70 reps from full, refill
    6 s on the machine; GS2+: SetCost row), then 3-10 s rest/look around; 15% of the time walking between machines.
  * load factor: kids mostly lift their top weight: working 1.0 (65%), heavy 1.3 (20%), light 0.5 (15%).
  * milestones (Config.Milestones): reps10 50, set 100, rank 150 (~1:15), growth 250 (GS1 ~2:30), exercises 200, armwin 400.
  * PRs (PrRewards): first 500 then 250, a new top tier every ~2.5 min early (the first at ~1:15).
  * arm wrestling: 55% of kids win their first one at 5-7 min: 110 x10 first-win = 1,100 (+ the 400 milestone), then a win
    (~150) every ~4 min.
  * chores: 30% of kids clean ~1 a minute (55 avg).
  * quests open at GS4 (after 15 min): not in this window.
  * boredom / quitting: patience lognormal median 11 s of "nothing happening"; a set pay toast, a PR, a milestone, a buy
    reset it. Reported: stay % at 5 / 10 / 15 min.
"""
import random, statistics, math

BAR1, PLATE1 = 600, 10000
SIM_MIN = 20

def kid(rng, per_rep, plate1=PLATE1, set_reps_min=8):
    rate = rng.uniform(0.8, 1.3)
    patience = math.exp(rng.gauss(math.log(11), 0.45))
    chores = rng.random() < 0.30
    armer = rng.random() < 0.55
    first_arm = rng.uniform(300, 420)
    t, coins, bought_bar, bar_t, plate_t = 0.0, 0, False, None, None
    stamina, bored, quit_t, set_coins_total, active = 70.0, 0.0, None, 0, 0.0
    next_pr, prs = 75.0, 0
    paid_ms = set()
    ms = {"reps10": (12, 50), "set": (30, 100), "rank": (75, 150), "growth": (150, 250), "exercises": (200, 200)}
    next_arm = first_arm
    def gain(n):
        nonlocal coins
        coins += n
    while t < SIM_MIN * 60:
        spurts = 0 if t < 150 else (1 if t < 300 else 2)
        cap = 70 if spurts < 2 else 50          # reps from a full bar (live GS0-1 ~70; proposed GS2 0.45 -> ~50)
        refill = 6 if spurts < 2 else 8
        if rng.random() < 0.15:                 # walk to another machine
            dt = rng.uniform(4, 8); t += dt; bored += dt * 0.7
            stamina = min(cap, stamina + 10 * dt)
        else:
            want = rng.randint(15, 35)
            reps = int(min(want, stamina))
            dt = reps / rate
            t += dt; active += dt; stamina -= reps
            load = rng.choices([1.0, 1.3, 0.5], [0.65, 0.20, 0.15])[0]
            if reps >= set_reps_min:
                pay = round(reps * per_rep * load)
                gain(pay); set_coins_total += pay
                if pay > 0: bored = 0
                else: bored += dt
            else:
                bored += dt
            if stamina < 5:
                t += refill; bored += refill * 0.5; stamina = cap
            else:
                rest = rng.uniform(3, 10); t += rest; bored += rest * 0.6
                stamina = min(cap, stamina + 10 * max(0, rest - 2))
        for k, (at, c) in ms.items():
            if k not in paid_ms and t >= at:
                paid_ms.add(k); gain(c); bored = 0
        if t >= next_pr:
            gain(500 if prs == 0 else 250); prs += 1; next_pr += rng.uniform(120, 200) * (1 + prs * 0.15); bored = 0
        if armer and t >= next_arm:
            gain(1500 if next_arm == first_arm else 150); next_arm = t + rng.uniform(200, 300); bored = 0
        if chores and rng.random() < dt / 60:
            gain(55)
        if not bought_bar and coins >= BAR1:
            coins -= BAR1; bought_bar, bar_t = True, t; bored = 0
        if bought_bar and plate_t is None and coins >= plate1:
            plate_t = t; coins -= plate1; bored = 0
        if bored > patience * 2.2 and quit_t is None:
            quit_t = t
    return bar_t, plate_t, quit_t, set_coins_total / max(1, active / 60)

def run(per_rep, plate1=PLATE1, n=2000, seed=7):
    rng = random.Random(seed)
    bars, plates, quits, rates = [], [], [], []
    for _ in range(n):
        b, p, q, r = kid(rng, per_rep, plate1)
        bars.append(b if b else 9e9); plates.append(p if p else 9e9); quits.append(q if q else 9e9); rates.append(r)
    med = lambda xs: statistics.median(xs) / 60
    stay = lambda m: sum(1 for q in quits if q > m * 60) / n * 100
    return med(bars), med(plates), statistics.median(rates), stay(5), stay(10), stay(15)

if __name__ == "__main__":
    print("per-rep | first plate price | first bar (min) | first plate (min) | set coins / active min | stay 5/10/15 min")
    for plate1 in (10000, 6000, 5000):
        for per_rep in (0, 4, 5, 6, 7, 8, 10, 12):
            b, p, r, s5, s10, s15 = run(per_rep, plate1)
            ps = f"{p:5.1f}" if p < 1e8 else "  >20"
            print(f"  {per_rep:>4}  | {plate1:>6} | {b:5.1f} | {ps} | {r:6.0f} | {s5:3.0f}% {s10:3.0f}% {s15:3.0f}%")
