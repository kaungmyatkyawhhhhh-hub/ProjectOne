# GYM ARC retention sim (4 Dec 2026): D1 / D7 for new players, calibrated to the real 28-day dashboard.
# Model (simple on purpose):
#  1. First-session length mix (real: 15.7% < 1 min, 21.0% 1-3 min, 39% still in at 5 min).
#  2. Base D1 by session length = GameAnalytics 2025 curve (0-3 min 4.3%, 7-12 7.9%, 13-18 10.2%, 19-24 11.5%, 25+ ~12.5%),
#     scaled so the live mix gives the real D1 7.06%.
#  3. Hooks multiply a reached player's chance to come back (assumptions, written next to each one).
#  4. D7 = D1 x the live D7/D1 ratio (1.36 / 7.06 = 0.193), with day-2..7 hooks lifting that ratio.
# Monte Carlo on 20,000 new players x 200 runs for p10-p90. Read the results as RELATIVE: which change moves D1 most.
import random, statistics

GA = [(3, 4.3), (7, 6.0), (12, 7.9), (18, 10.2), (24, 11.5), (999, 12.5)]  # (upper minute, D1 %)
LIVE_MIX = [0.37, 0.24, 0.15, 0.08, 0.05, 0.11]      # live: <3, 3-7, 7-12, 12-18, 18-24, 24+ (39% at 5 min, mean ~7-9 min)
# Christmas build (10-min plan + long-session plan): the sims say >90% of 3-min survivors pass 10 min; we take HALF of that
# gain (the sims are a ceiling) and keep the <3 min share a little lower (calmer first minutes, 2b/2d).
XMAS_MIX = [0.32, 0.14, 0.14, 0.12, 0.09, 0.19]

def base_d1(mix):
    return sum(m * d for m, (_, d) in zip(mix, GA)) / 100

SCALE = 0.0706 / base_d1(LIVE_MIX)

# share of new players who reach each moment (live -> Christmas build)
REACH = {
    "gs1": (0.62, 0.75),   # first Growth Spurt (funnel 61.7%)
    "gs2": (0.31, 0.50),   # Growth Spurt 2 (28d 30.8%)
    "min10": (0.30, 0.45), # 10 minutes in the first session
    "min5": (0.39, 0.55),
}

def sim(hooks, xmas=True, n=20000, seed=1):
    rng = random.Random(seed)
    mix = XMAS_MIX if xmas else LIVE_MIX
    k = 1 if xmas else 0
    d1 = d7 = 0
    for _ in range(n):
        r, acc, b = rng.random(), 0, 0
        for i, m in enumerate(mix):
            acc += m
            if r < acc: b = i; break
        p = GA[b][1] / 100 * SCALE
        long_ = b >= 2           # 7+ minutes
        mult = 1.0
        teen = rng.random() < 0.37   # 13+ (dashboard ages 13-15 12.5, 16-17 8.0, 18-20 6.7, 21+ 10.2)
        # --- favourite prompt (Roblox: a favourite puts the game in the kid's Favorites sort on Home)
        fav_reach = REACH["gs2"][k] if not hooks.get("fav_early") else (REACH["min5"][k] if b >= 1 else 0)
        if hooks.get("fav_on") and rng.random() < fav_reach and rng.random() < 0.25:   # assume 25% tap Favourite
            mult *= 1.35                                                                 # assume favouriters return 35% more
        # --- notifications (13+ only, needs notify_key)
        if hooks.get("notify_send") and teen and long_ and rng.random() < 0.30:         # 30% opt in when asked
            mult *= 1.25
        # --- come-back gift that kids can SEE and WANT
        if hooks.get("gift_visible") and long_:
            mult *= 1.15      # visible locked present + countdown + worth wanting (vs a Dex line + 500 coins)
        if hooks.get("gift_early") and b == 1:
            mult *= 1.10      # promise shown at 3-7 min too (now only 8 min / after GS1)
        # --- end-of-session cliffhanger (Growth Spurt bar at 80%+ when they leave, "x2 EXP waiting tomorrow")
        if hooks.get("tomorrow_boost") and long_:
            mult *= 1.08
        # --- advent calendar (Christmas): a new present every day, visible on the HUD
        if hooks.get("advent") and b >= 1:
            mult *= 1.10
        p1 = min(p * mult, 0.6)
        came1 = rng.random() < p1
        if came1: d1 += 1
        # D7: live ratio 0.193 of D1; day-2..7 hooks lift it
        ratio = 0.193
        if hooks.get("streak7"): ratio *= 1.15      # a visible day-7 prize (title + aura) on the login calendar
        if hooks.get("advent"): ratio *= 1.10
        if hooks.get("notify_send") and teen: ratio *= 1.15
        if hooks.get("friend"): ratio *= 1.05        # friends who play together come back together (co-play)
        p7 = p1 * ratio
        if rng.random() < p7: d7 += 1
    return d1 / n * 100, d7 / n * 100

def runs(hooks, xmas=True, R=60):
    a = [sim(hooks, xmas, seed=s) for s in range(R)]
    d1 = sorted(x[0] for x in a); d7 = sorted(x[1] for x in a)
    return statistics.mean(d1), d1[int(R*.1)], d1[int(R*.9)], statistics.mean(d7)

CASES = [
    ("LIVE build (calibration)", {}, False),
    ("Christmas build as is (fav at GS2, no notify sending)", {"fav_on": 1, "advent": 1}, True),
    ("+ favourite asked at the 5-min gift (not GS2)", {"fav_on": 1, "fav_early": 1, "advent": 1}, True),
    ("+ notify_key set (notifications really sent)", {"fav_on": 1, "advent": 1, "notify_send": 1}, True),
    ("+ come-back gift visible + worth it", {"fav_on": 1, "advent": 1, "gift_visible": 1}, True),
    ("+ promise shown at 3-7 min too", {"fav_on": 1, "advent": 1, "gift_early": 1}, True),
    ("+ tomorrow x2 EXP waiting", {"fav_on": 1, "advent": 1, "tomorrow_boost": 1}, True),
    ("+ day-7 prize on the calendar (D7 only)", {"fav_on": 1, "advent": 1, "streak7": 1}, True),
    ("TOP 12 together (no notify)", {"fav_on": 1, "fav_early": 1, "advent": 1, "gift_visible": 1, "gift_early": 1,
                                     "tomorrow_boost": 1, "streak7": 1, "friend": 1}, True),
    ("TOP 12 + notify_key set (owner)", {"fav_on": 1, "fav_early": 1, "advent": 1, "gift_visible": 1, "gift_early": 1,
                                        "tomorrow_boost": 1, "streak7": 1, "friend": 1, "notify_send": 1}, True),
]

if __name__ == "__main__":
    print(f"scale={SCALE:.3f}  live base D1={base_d1(LIVE_MIX)*SCALE*100:.2f}%  xmas mix base D1={base_d1(XMAS_MIX)*SCALE*100:.2f}%")
    print(f"{'case':58} {'D1 mean':>8} {'p10':>6} {'p90':>6} {'D7':>6}")
    for name, h, x in CASES:
        m, lo, hi, d7 = runs(h, x)
        print(f"{name:58} {m:7.2f}% {lo:5.2f}% {hi:5.2f}% {d7:5.2f}%")
