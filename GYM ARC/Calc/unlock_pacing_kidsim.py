"""Impatient-kid sim: GYM ARC first 15 minutes, live (v3958) vs the unlock-pacing build (15 Dec 2026).

Timelines come from the read-only Studio pace sim (real Config.Gains.PerRep, Machines, Stamina, GrowthSpurts;
normal play = 1.9 s a rep, x1.25 rep quality, 8 s per machine switch) converted to real minutes with
real = 1.3 x model + 0.7 min (walking, tutorial lines, cutscenes, menus). Kids start BLIND: only on-screen events count.

Kid model (impatient-kid-sim skill): boredom +1/s when nothing happens; x0.5 while something is pressable (lifting);
x1.4 while waiting on an empty stamina bar; rewards cut boredom (NEW things most, repeats less, habituation);
a popup landing within 20 s of another is noise (+3 boredom, missed message). Patience lognormal, median 11 s.
"""
import math
import random

random.seed(7)

# (second, kind, label). kinds: grow = growth spurt, new = a new feature/thing, win = arm-wrestle win,
# popup = a card/offer that interrupts, small = a repeat reward (milestone coins, rank tick), offer = a Robux offer card
LIVE = [
    (15, "small", "first rep"), (40, "small", "bench set"), (75, "small", "squat"), (105, "small", "crunch"),
    (130, "small", "pull-up"), (198, "grow", "GS1"), (205, "new", "POSES tile"),
    (255, "win", "Benny (tutorial)"), (262, "new", "TRAINERS tile"), (268, "popup", "free trainer roll chip"),
    (300, "small", "milestone 25%"), (330, "new", "ITEMS tile"), (380, "small", "milestone 50%"),
    (450, "small", "milestone 75%"), (516, "grow", "GS2"), (522, "new", "GENETICS tile + tip"),
    (530, "popup", "DAILY calendar card"), (536, "popup", "XMAS / PASS tiles + canes card"),
    (545, "popup", "today's quest card"), (560, "popup", "event chip (gift lift)"),
    (650, "small", "rank tick"), (744, "grow", "GS3"), (748, "new", "CREW + AURAS + PUMP SHOP"),
    (760, "offer", "starter pack card"), (790, "offer", "Robux lift boost slab"), (822, "grow", "GS4"),
    (900, "small", "milestone"),
]
LIVE_WAIT = [(0, 198, 0.08), (198, 516, 0.12), (516, 744, 0.22), (744, 900, 0.18)]  # stamina wait share

NEW = [
    (15, "small", "first rep"), (40, "small", "bench set"), (75, "small", "squat"), (105, "small", "crunch"),
    (130, "small", "pull-up"), (150, "grow", "GS1"), (156, "new", "NEW: POSES + ARM WRESTLING"),
    (215, "win", "Benny (tutorial)"), (250, "small", "milestone 25%"), (300, "small", "milestone 50%"),
    (340, "small", "milestone 75%"), (378, "grow", "GS2"), (384, "new", "NEW: ITEMS + GEAR"),
    (420, "new", "NEXT OPPONENT card (ladder rung 1)"), (470, "win", "Twig (ladder rung 1)"),
    (520, "small", "rank tick"), (570, "small", "milestone"), (570, "new", "first bar (if price fits)"),
    (612, "grow", "GS3"), (618, "new", "NEW: TRAINERS (free roll)"), (680, "win", "Snack Break (rung 2)"),
    (720, "small", "milestone"), (800, "small", "milestone"), (840, "grow", "GS4"), (846, "new", "NEW: DAILY QUESTS"),
    (900, "small", "milestone"),
]
# version B: + Growth Spurt 2 about a minute sooner (GS2 requiredLevel 15 -> 13), everything after it shifts with it
def shifted(events, after, by):
    return [(t - by if t >= after else t, k, l) for t, k, l in events]
NEW_B = shifted(NEW, 370, 60)
NEW_WAIT = [(0, 150, 0.0), (150, 378, 0.06), (378, 612, 0.10), (612, 900, 0.14)]

K = 0.32  # boredom a second; calibrated in main() so LIVE keeps the funnel's 64% at Growth Spurt 1
VALUE = {"grow": 28, "new": 18, "win": 22, "small": 6, "popup": 2, "offer": -2}


def wait_share(waits, t):
    for a, b, s in waits:
        if a <= t < b:
            return s
    return waits[-1][2]


def run_kid(events, waits, patience):
    boredom, seen = 0.0, {}
    events = sorted(events)
    last_popup = -99
    ei = 0
    for t in range(0, 900):
        waiting = random.random() < wait_share(waits, t)
        rate = 1.4 if waiting else 0.5
        boredom += rate * K
        while ei < len(events) and events[ei][0] <= t:
            _, kind, _label = events[ei]
            ei += 1
            if kind in ("popup", "offer"):
                if t - last_popup < 20:
                    boredom += 3  # stacked: noise, the message is missed
                last_popup = t
            n = seen.get(kind, 0)
            seen[kind] = n + 1
            boredom -= VALUE[kind] / (1 + 0.15 * n)
            boredom = max(boredom, 0)
        if boredom > patience:
            return t
    return 900


def stay(events, waits, median=11.0, kids=3000):
    marks = [120, 300, 420, 600, 900]
    left = []
    for _ in range(kids):
        p = random.lognormvariate(math.log(median), 0.45)
        left.append(run_kid(events, waits, p))
    return [sum(1 for x in left if x >= m) / kids for m in marks], sum(left) / kids / 60


def calibrate():
    global K
    lo, hi = 0.02, 0.4
    for _ in range(14):
        K = (lo + hi) / 2
        random.seed(1)
        kids = 1500
        at_gs1 = sum(1 for _ in range(kids) if run_kid(LIVE, LIVE_WAIT, random.lognormvariate(math.log(11.0), 0.45)) >= 198) / kids
        if at_gs1 > 0.64: lo = K
        else: hi = K
    print(f"calibrated K = {K:.3f} boredom/s (LIVE: 64% still playing at its Growth Spurt 1, 3:18, real funnel 7-8 Dec)")


def main():
    calibrate()
    random.seed(7)
    print("stay %          2 min  5 min  7 min 10 min 15 min  mean min")
    for name, ev, w in (("LIVE v3958", LIVE, LIVE_WAIT), ("UNLOCK PACING", NEW, NEW_WAIT), ("B: + GS2 sooner", NEW_B, NEW_WAIT)):
        for med in (7.0, 11.0, 16.0):
            s, mean = stay(ev, w, med)
            print(f"{name:14} p{int(med):>2}  " + "  ".join(f"{x*100:5.0f}" for x in s) + f"  {mean:6.1f}")
    print()
    print("first 10 minutes, version B (shipped):")
    for t, kind, label in NEW_B:
        if t <= 600:
            print(f"  {t//60}:{t%60:02d}  {kind:6} {label}")


if __name__ == "__main__":
    main()
