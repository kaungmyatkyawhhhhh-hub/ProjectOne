"""Money v2 pacing (15 Dec 2026, owner: lifting pays NO cash, like Powerlifters). Cash = gym chores + 4 daily quests +
login calendar + arm-wrestle wins (+ Coach Dex's one-time chain). Flat at every level. Checks when a free player who plays
M minutes a day can buy each item of the cash chain (gear I-IV x2, bars LV1-4, plates 2-8) buying cheapest-first, vs the
~28 h EXP ladder (GS25), and the longest wait between buys."""
import random
random.seed(5)
CHORE = {"trash": 40, "puddle": 70, "plate": 55}
CHORES_PER_MIN = {"solo": 1.2, "busy": 0.6}          # what a player actually cleans while mostly lifting
DAILY = [2000, 3000, 5000, 4000]                     # reps, chores, PRs, arm wins (needs ~25 min of play)
LOGIN = [100, 1000, 300, 400, 500, 700, 5000]
ARM_PER_MIN = 25                                      # ~1 ladder win / 6 min at ~150 a win, averaged over the session
CHAIN = [("Belt I", 1500), ("Wraps I", 1500), ("Bar LV1", 2500), ("Belt II", 6000), ("Wraps II", 6000), ("Plate 120", 10000),
         ("Bar LV2", 12000), ("Plate 140", 18000), ("Belt III", 20000), ("Wraps III", 20000), ("Plate 160", 30000),
         ("Bar LV3", 35000), ("Plate 180", 45000), ("Belt IV", 50000), ("Wraps IV", 50000), ("Plate 200", 70000),
         ("Bar LV4", 90000), ("Plate 220", 100000), ("Plate 240", 150000)]
def run(min_per_day, crowd):
    cash = 0; t_play = 0; out = []; i = 0; day = 0; last = 0; gaps = []
    while i < len(CHAIN) and day < 200:
        per_min = CHORES_PER_MIN[crowd] * sum(CHORE.values()) / 3 + ARM_PER_MIN
        cash += per_min * min_per_day + LOGIN[day % 7]
        cash += sum(DAILY) if min_per_day >= 25 else sum(DAILY[:2])
        t_play += min_per_day; day += 1
        while i < len(CHAIN) and cash >= CHAIN[i][1]:
            cash -= CHAIN[i][1]; out.append((day, t_play / 60, CHAIN[i][0])); gaps.append(day - last); last = day; i += 1
    return out, max(gaps), per_min
for m, crowd in ((30, "busy"), (60, "solo"), (60, "busy"), (120, "busy")):
    out, gap, pm = run(m, crowd)
    print(f"\n{m} min/day, {crowd} server: ~{pm*60:,.0f} cash/h from chores+arm, +{sum(DAILY):,} quests/day")
    for d, h, n in out: print(f"  day {d:3d} ({h:5.1f} h played)  {n}")
    print(f"  longest wait between buys: {gap} days")
