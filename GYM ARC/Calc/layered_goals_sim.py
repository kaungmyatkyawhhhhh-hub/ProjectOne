# Layered goals check (15 Dec 2026, unlock-pacing session). Owner: "grind for days, weeks, months ... not bored or tired".
# Medium goal = something that lands (spurt, ladder rung, daily quest done, bar upgrade); small pop = growth milestone
# 25/50/75% (coins) + the medium ones. Reports the longest stretch without each, at 10 min, 1 h, day 3, day 14.
# Inputs (live Studio 15 Dec): GrowthSpurts.TargetMinutes; GS1-12 real minutes from the unlock-pacing pace sim;
# ArmLadder rung r opens at ~r/2 spurts (rung.spurts); DailyQuests 4 a day; Bars 3,600(->600)/44k/110k/320k.
# Player: 1 h a day after day 1 (day 1 = 1 h too). It's a model.
import itertools

TARGET = [2,5,5,5,5,5,20,25,30,35,40,40,60,65,70,75,80,90,120,130,140,150,160,170,180]
REAL_1_12 = [2.5,5.3,9.5,14,17,21,33,48,69,97,144,192]   # real-minute estimates, new pacing
scale = (REAL_1_12[11]-REAL_1_12[5]) / sum(TARGET[6:12])  # late spurts run at this share of their target
spurt_t = REAL_1_12[:]
for m in TARGET[12:]:
    spurt_t.append(spurt_t[-1] + m*scale)

RUNG_SPURTS = [r*25/45 for r in range(1,46)]  # regular rungs ~ r*0.556 spurts (bosses/legends at their GS)
def at_spurt(x):  # play-minute where fractional spurt x is reached
    prev_t, prev_s = 0.0, 0.0
    for i,t in enumerate(spurt_t):
        if x <= i+1:
            return prev_t + (x-prev_s)*(t-prev_t)
        prev_t, prev_s = t, i+1
    return spurt_t[-1]

events = []  # (minute, kind, size)
for i,t in enumerate(spurt_t):
    events.append((t, f"GS{i+1}", "medium"))
    prev = spurt_t[i-1] if i else 0
    for f in (0.25,0.5,0.75):
        events.append((prev+(t-prev)*f, "milestone", "small"))
for k in range(1,51):
    s = k*0.5 + 0.3  # a rung ~ a fight a little after its power is there
    events.append((at_spurt(min(s,25)), f"rung{k}", "medium"))
# daily quests: 4 a day, spread over the day's hour (day 1: at 15/30/45/60 min)
import sys
HOURS = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0   # play hours a day
EXTRAS = len(sys.argv) > 2 and sys.argv[2] == "extras"
for day in range(60):
    for q in range(4):
        events.append((day*60*HOURS + 12 + q*14, "quest", "medium"))
    # (money v3997) after the daily bonus: an extra quest every 20 min, up to 8 a day (DailyQuests.ExtraEvery/ExtraMax)
    if EXTRAS:
        for e in range(8):
            t = day*60*HOURS + 12 + 3*14 + 20*(e+1)
            if t < (day+1)*60*HOURS: events.append((t, "extra quest", "medium"))
events.sort()

def worst_gap(lo, hi, sizes):
    ts = [lo] + [t for t,_,s in events if lo <= t <= hi and s in sizes] + [hi]
    g = max(b-a for a,b in zip(ts, ts[1:]))
    return g

print("spurt real minutes:", [round(t) for t in spurt_t])
print(f"GS25 at {spurt_t[-1]/60:.1f} h of play (~day {spurt_t[-1]/60:.0f} at 1 h/day)")
print("window            longest gap: medium  any-pop   (goal: medium <= 20 min, pop <= 3 min)")
D = 60*HOURS
print(f"player: {HOURS} h a day" + (" + extra quests (v3997)" if EXTRAS else ""))
for name, lo, hi in [("first 10 min",0,10),("first hour",0,60),("day 3",2*D,3*D),("day 14",13*D,14*D)]:
    print(f"{name:18} {worst_gap(lo,hi,{'medium'}):6.0f}   {worst_gap(lo,hi,{'medium','small'}):6.0f}")
