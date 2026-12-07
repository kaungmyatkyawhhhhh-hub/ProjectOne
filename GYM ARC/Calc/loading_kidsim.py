"""GYM ARC loading screen kid sims (7 Dec 2026).

Two kids look at the loading screen from first frame to PLAY:
- the quality nerd counts cheap tells vs wow moments (log scale per tell kind),
- the impatient kid may leave each second once the wait feels long.
Kids start blind: they only get what is on screen, second by second.
It's a model: the real check is a phone cold join + retention on the dashboard.
"""
import math, random

# Per version: seconds to PLAY (Studio-measured, cached), and the screen's state over time.
# tell windows: (kind, start_s, end_s or None = whole load); wows: (kind, at_s)
VERSIONS = {
    "A before (v2934)": dict(
        to_play=13.2,
        tells=[("no logo / no art, dark gradient", 0, 9.0), ("see-through cream slab on bar", 0, None),
               ("soft grey outlines on snow", 0, None), ("bubbly round pills / breathing logo", 0, None),
               ("PLAY off-centre on notch phone", 13.2, None), ("nothing new happens", 3, 9)],
        wows=[("logo appears", 9.0)], feedback=0.4),
    "B v2935 (built)": dict(
        to_play=11.0,
        tells=[("key art late, dark gradient", 1.0, 7.0), ("thin regular tagline/tip next to heavy words", 0, None),
               ("pale flat gold", 0, None)],
        wows=[("logo slam + clank", 0.8), ("foot clank 5'0", 4.0), ("foot clank 6'0", 7.5), ("foot clank 7'0", 10.5),
              ("PLAY lands with thud", 11.0)], feedback=1.0),
    "C + paintover pass": dict(
        to_play=11.0,
        tells=[("key art late, dark gradient", 1.0, 7.0)],
        wows=[("logo slam + clank", 0.8), ("foot clank 5'0", 4.0), ("foot clank 6'0", 7.5), ("foot clank 7'0", 10.5),
              ("PLAY lands with thud", 11.0)], feedback=1.0),
    "D + tiny art stand-in first": dict(
        to_play=11.0, tells=[],
        wows=[("logo slam + clank", 0.8), ("world art in", 1.5), ("foot clank 5'0", 4.0), ("foot clank 6'0", 7.5),
              ("foot clank 7'0", 10.5), ("PLAY lands with thud", 11.0)], feedback=1.0),
}

def nerd(v, rng):
    end = v["to_play"] + 2  # looks 2 s at the PLAY screen
    counts = {}
    t = 0.0
    while t < end:
        for kind, a, b in v["tells"]:
            if a <= t < (b if b is not None else end) and rng.random() < 0.55:  # notices it this look
                counts[kind] = counts.get(kind, 0) + 1
        t += 1.0
    wows = sum(1 for _, at in v["wows"] if rng.random() < 0.8)
    score = 1.6 * math.log(1 + wows) - sum(0.9 * math.log(1 + c) for c in counts.values())
    return score, counts

def impatient(v, rng):
    # hazard per second once past 6 s; progress feedback (feet, clanks, a growing ruler) halves it
    for s in range(int(math.ceil(v["to_play"]))):
        if s >= 6 and rng.random() < 0.035 / (1 + v["feedback"]):
            return False
    return True

N = 2000
for name, v in VERSIONS.items():
    rng = random.Random(7)
    likes, tells_tot, kinds = 0, 0, {}
    stay = 0
    for _ in range(N):
        sc, c = nerd(v, rng)
        likes += sc > 0
        tells_tot += sum(c.values())
        for k, n in c.items(): kinds[k] = kinds.get(k, 0) + n
        stay += impatient(v, rng)
    top = sorted(kinds.items(), key=lambda kv: -kv[1])[:3]
    print(f"{name:30s} to PLAY {v['to_play']:4.1f}s | tells/load {tells_tot/N:4.1f} | nerd likes {likes/N:4.0%} | "
          f"impatient stay {stay/N:4.0%} | top: " + "; ".join(f"{k} {n/N:.1f}" for k, n in top))
