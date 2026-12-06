"""WINTER LIFTS phase 2 economy (7 Dec 2026): days to earn each ladder step for a free player, a Holiday Pass player
and a 399 R$ pack buyer, from today (7 Dec) to the end (EndsAt = 7 Jan 00:00 UTC, 31 days).

Earning model (Config.Advent, live v2859):
  reps: 1 cane / 15 reps; ~0.7 reps a second over a lifting minute (walking, menus, stamina waits) = 42 reps/min
  BLIZZARD: 60 s of every 600 s, reps count 3x; golden cane 1/25 (1/8 in a Blizzard) = 10 canes instead of 1
  Holiday Pass: x2 on rep canes
  MEGA GIFT LIFT: every 10 min; a player joins ~1 in 2 rounds they're online for; Pay 5 + Bonus 20 a round (approx);
    the first gift of the day +25
  calendar: the day's canes (10-100, Config.Advent.Rewards) on every day the player plays (missed days stay claimable,
    so a player who plays N days collects ~N days' worth); days 14/21/24 give the Gingerbread / Santa Hat / Frost Titan
    FREE (a player who waits never buys them; worst case below assumes they buy them early)
Player types (minutes of lifting a day, days played a week): casual 20 / 4, regular 45 / 6, grinder 120 / 7.
A spread of 2,000 kids per type (minutes lognormal around the type, days random) gives the median + the 25% slow end.
"""
import random, statistics

random.seed(11)
REPS_PER_MIN = 42
RPC = 15
CAL = [10, 10, 15, 10, 15, 15, 40, 15, 20, 20, 20, 20, 25, 50, 25, 25, 25, 30, 30, 30, 60, 35, 40, 100]
DAYS_LEFT = 31           # 7 Dec .. 6 Jan
TODAY = 7                # calendar day today (days 1-6 already claimable: catch-up)

def canes_per_min(pass_x2=False):
    # per 10-min cycle: 9 min normal + 1 min blizzard (3x reps), golden canes
    normal = 9 * REPS_PER_MIN / RPC * (1 + 9 / 25)
    bliz = 1 * REPS_PER_MIN * 3 / RPC * (1 + 9 / 8)
    per = (normal + bliz) / 10
    return per * (2 if pass_x2 else 1)

def day_income(mins, pass_x2):
    reps = mins * canes_per_min(pass_x2)
    rounds = mins / 10 * 0.5
    gift = rounds * 25 + (25 if rounds >= 0.5 else 0)
    return reps + gift

def simulate(kind, ladder, pass_x2=False, pack=0, kids=2000):
    base = {"casual": (20, 4), "regular": (45, 6), "grinder": (120, 7)}[kind]
    results = {name: [] for name, _ in ladder}
    for _ in range(kids):
        mins = random.lognormvariate(0, 0.35) * base[0]
        week_days = base[1]
        canes = pack
        cal_day = TODAY
        spent = 0
        nxt = 0
        cum = []
        s = 0
        for name, price in ladder:
            s += price
            cum.append((name, s))
        got = {}
        first = True
        for d in range(DAYS_LEFT):
            if random.random() < week_days / 7:
                canes += day_income(mins, pass_x2)
                # calendar: catch up everything open so far on the first day, then today's present
                if first:
                    canes += sum(CAL[:min(TODAY, 24)])
                    first = False
                elif cal_day + d <= 24:
                    canes += CAL[cal_day + d - 1]
            for name, total in cum:
                if name not in got and canes >= total:
                    got[name] = d + 1
        for name, _ in ladder:
            results[name].append(got.get(name, 99))
    return results

def table(ladder):
    rows = []
    cases = [("free casual", "casual", False, 0), ("free regular", "regular", False, 0), ("free grinder", "grinder", False, 0),
             ("Holiday Pass regular", "regular", True, 0), ("399 pack + regular", "regular", False, 1600)]
    print(f"{'case':22}" + "".join(f"{n[:12]:>13}" for n, _ in ladder))
    for label, kind, px, pack in cases:
        r = simulate(kind, ladder, px, pack)
        cells = []
        for n, _ in ladder:
            med = statistics.median(r[n])
            cells.append("never" if med >= 99 else f"day {med:.0f}")
        print(f"{label:22}" + "".join(f"{c:>13}" for c in cells))

if __name__ == "__main__":
    print(f"free canes per lifting minute: {canes_per_min():.2f} (pass {canes_per_min(True):.2f}); "
          f"a regular's day (45 min): ~{day_income(45, False):.0f} + calendar")
    LIVE = [("Santa Hat", 40), ("Gingerbread", 200), ("Frost Titan", 750)]
    print("\nLIVE ladder (990): days until the player can have bought everything up to that step (median, days from 7 Dec)")
    table(LIVE)
    NEW = LIVE + [("Blizzard Boss", 400), ("Blizzard Aura", 1500), ("Blizzard Crown", 3000)]
    print(f"\nNEW ladder ({sum(p for _, p in NEW):,})")
    table(NEW)
