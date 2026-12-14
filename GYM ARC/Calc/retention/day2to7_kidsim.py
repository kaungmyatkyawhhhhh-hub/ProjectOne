"""Days 2-7 return model for GYM ARC (14 Dec 2026). A kid comes back on day d if the PULL of what they can see waiting
beats their boredom. Calibrated so the LIVE setup gives D1 ~7% (live 5-9%). Pulls are guesses: read the
difference between versions, not the totals. Each kid: patience ~ lognormal; pull habituates (x0.85 per day seen).
Reasons a kid can SEE at the end of a session (no explaining game words):
  goal   - next Growth Spurt / boss is close (shown on the goal card); strong if the next one fits in one session
  streak - streak card "DAY 3 of 7, day 7 = new trainer"
  quests - 3 daily quests (new tomorrow)
  meet   - daily highlight (the 10-min meet, a named time)
  weekly - weekly boss rematch / leaderboard reset (only near day 7)
"""
import random, math
def run(v, kids=20000, seed=1):
    rng = random.Random(seed); stay = [0]*8
    for _ in range(kids):
        pat = math.exp(rng.gauss(0, 0.6))  # 1 = median kid
        seen = 0; missed = 0; gs = 0
        for d in range(1, 8):
            gs += v['spurts_per_session']
            pull = 0.0
            pull += v['goal'] * (1.0 if v['spurts_per_session'] >= 1 else 0.5)
            if v['streak']: pull += 0.25 + (0.35 if d == 6 else 0)   # day 7 reward visible on day 6
            if v['quests']: pull += 0.20
            if v['meet']: pull += 0.15
            if v['weekly'] and d >= 5: pull += 0.30
            if v['boss_in_reach'] and d <= 5: pull += 0.25
            pull *= (0.85 ** seen) * (1 + v['commit'] * seen)  # kids who came back are hooked (live D7 1.4% vs D1 7%)
            p = 1 - math.exp(-pull * v['k'] / pat)
            p *= 0.5 ** missed  # forgetting: each missed day halves the pull
            if rng.random() < p: stay[d] += 1; seen += 1; missed = 0
            else: missed += 1
    return [round(100*s/kids, 1) for s in stay[1:]]
BASE = dict(k=0.085, commit=2.2, spurts_per_session=0.6, goal=0.5, streak=True, quests=True, meet=False, weekly=False, boss_in_reach=False)
V = [
 ('A live (6 spurts, alters ~75-115 min each)', dict(BASE)),
 ('B 25 spurts (GS7-12 = 20-40 min: ~1 a session)', dict(BASE, spurts_per_session=1.2, goal=0.7)),
 ('C B + next roaming boss in reach (every 5 GS)', dict(BASE, spurts_per_session=1.2, goal=0.7, boss_in_reach=True)),
 ('D C + daily meet highlight', dict(BASE, spurts_per_session=1.2, goal=0.7, boss_in_reach=True, meet=True)),
 ('E D + weekly boss rematch / board reset', dict(BASE, spurts_per_session=1.2, goal=0.7, boss_in_reach=True, meet=True, weekly=True)),
 ('F E without the streak (sensitivity)', dict(BASE, spurts_per_session=1.2, goal=0.7, boss_in_reach=True, meet=True, weekly=True, streak=False)),
]
print('version | D1 | D2 | D3 | D4 | D5 | D6 | D7  (% of day-0 kids back on that day (D1..D7, may skip days); calibrated: A ~ live D1 7%, D7 ~1.4%)')
for name, v in V: print(name, '|', ' | '.join(str(x) for x in run(v)))
