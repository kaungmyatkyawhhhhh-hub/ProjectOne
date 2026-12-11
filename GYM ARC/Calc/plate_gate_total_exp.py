"""GYM ARC plate gate = TOTAL strength EXP, timed to the coin price (10 Dec 2026, plates-vip).
Owner: "make the plate requirements the strength exp and not just mid chest, and i also think the plate requimrent for exp
is too low since the coin requimrent is so high".

Live (read from Studio, 10 Dec): PlateTiers prices 0 / 100K / 200K / 400K / 800K / 1.6M / 3.2M / 6.4M coins.
Buy gate today (PlateTiers.CanBuy): the best plate machine's MAIN muscle EXP >= GateExp(k, 1) (the alter ladder
346, 380, 426, 473, 534, 581, 632, 767, 880: step 1 of tier k) OR the old total >= NeedExp(k).
Coins a rep = tier.coins x boosts x cards x TempoScale; a free player's coins a minute ~ tier.coins x 41 (tempo-neutral).

Timeline: number_curve_sim.py's FADE run (live goals, calibrated GS6 = 27 min), 18 muscles together, EXP never drops
(10 Dec bank: a spurt banks all of a muscle's EXP, an alter 75%). Shown (top bar) number = big EXP / (RepUnitXp x 98.04).
Coins: every rep's coins, plates bought in order the moment both the coins and the gate are there (no other spending,
no playtime / daily coins: both left out, they roughly cancel for a free player).
The NEW gate for tier k = the top-bar EXP at the minute its coins are there (rounded to 2 significant digits), so both
arrive together. Run: python plate_gate_total_exp.py
"""
import math
import number_curve_sim as N

UNIT_BIG = (34 * 0.75 / 1.05) * 98.04        # big EXP per shown (small) EXP
PRICES_OLD = [0, 100e3, 200e3, 400e3, 800e3, 1.6e6, 3.2e6, 6.4e6]
# (10 Dec, founder) x1.5 a tier from 120 LB; gates = the top-bar EXP when the coins arrive, x0.85 (coins the sim leaves out)
PRICES = [0, 100e3, 150e3, 225e3, 340e3, 510e3, 760e3, 1.14e6]
GATE_SHARE = 0.85
NAMES = ["100", "120", "140", "160", "180", "200", "220", "240"]
LADDER = [346, 380, 426, 473, 534, 581, 632, 767, 880]
def gate_level(k):   # PlateTiers.Gate(k, 1), k = 1..8
    lo, hi = LADDER[min(k, 8) - 1], LADDER[min(k + 1, 9) - 1]
    return math.ceil(lo + (hi - lo) / 13 - 1e-9)
def shown(L): return (L * L + 19 * L) * 98.04            # one muscle, big units
def small(big): return big / UNIT_BIG
def coins_rep(L, owned):
    base = N.coin_step(L)                               # the live ladder's coins (2 .. 32 at the Gem Mine top)
    return base * (1 + 0.09 * owned) if L >= 346 else base   # + 9% a plate tier owned (lifting its top step)
def nice(x):
    e = 10 ** (math.floor(math.log10(x)) - 1)
    return round(x / e) * e
def fmt(x):
    for u, d in (("B", 1e9), ("M", 1e6), ("K", 1e3)):
        if abs(x) >= d: return ("%.3g" % (x / d)) + u
    return "%.0f" % x

def simulate(minutes=4000, dt=0.05):
    F = N.calibrate()
    gs3 = [9, 22, 34, 38, 47, 54]                       # FADE goals (number_curve_sim)
    L, t, spurts, alters, best = 0.0, 0.0, 0, 0, 0.0
    bank, coins, wallet, owned = 0.0, 0.0, 0.0, 0
    old_t, coin_t, total_at = {}, {}, []
    while t <= minutes:
        bonus = N.GS[spurts - 1][1] if spurts else 1.0
        total = 1 + (bonus - 1) + 0.3
        dim = N.fade_dim(L) if alters < N.FADE_UNTIL else 1 / (1 + L / 50)
        xp_rep = 34 * N.TEMPO * N.step_gains(L) * total * N.Q * N.gym(best) * N.alter_bonus(alters) * dim
        x = N.xp_to(L) + xp_rep * F * N.REPS_MIN * dt
        cap = gs3[spurts] if spurts < 6 else math.inf
        L = min((-19 + math.sqrt(361 + 4 * x)) / 2, cap)
        if spurts < 6 and L >= gs3[spurts]:
            spurts += 1   # (number_curve_sim's calibrated timing: no level reset modelled; the GS banks are tiny next to the plate gates)
        best = max(best, L)
        c = coins_rep(L, owned) * N.REPS_MIN * dt
        coins += c; wallet += c
        if alters < 15 and spurts == 6 and L >= N.ALTERS[alters]:
            alters += 1
            keep = (-19 + math.sqrt(361 + 4 * N.KEEP * N.xp_to(L))) / 2
            bank += 18 * (shown(L) - shown(keep)); L = keep
        top_bar = small(bank + 18 * shown(L))
        total_at.append((t, top_bar))
        for k in range(1, 9):
            if k not in old_t and spurts == 6 and L >= gate_level(k):
                old_t[k] = (t, top_bar)
        # buy in order once the coins are there (the coin clock; the gate is set to match it)
        k = owned + 1
        if k <= 8 and wallet >= PRICES[k - 1] and (k > 1 or k in old_t):
            wallet -= PRICES[k - 1]; owned = k; coin_t[k] = (t, top_bar)
        t += dt
    return old_t, coin_t, total_at

if __name__ == "__main__":
    old_t, coin_t, total_at = simulate()
    print("tier | coin price | old gate (main muscle EXP, top-bar units) | old gate met (min) | coins there (min) | NEW gate (top-bar total EXP)")
    prev = 0.0
    for k in range(1, 9):
        o = old_t.get(k); c = coin_t.get(k)
        og = small(shown(gate_level(k)))
        new = nice(c[1] * GATE_SHARE) if c else float("nan")
        print("%3s LB | %9s | %8s (L%d) | %6.0f | %6s | %s" % (NAMES[k - 1], fmt(PRICES[k - 1]), fmt(og), gate_level(k),
              o[0] if o else -1, ("%.0f" % c[0]) if c else "never in 4000 min", fmt(new) if c else "-"))
