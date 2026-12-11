"""GYM ARC upgradeable bars: economy check (10 Dec 2026, plates-vip). Same timeline as plate_gate_total_exp.py
(number_curve_sim FADE run, live coin_step coins, x1.5 plate prices, total-EXP gates).
A bar is bought the moment its coins are there once the previous plate band is owned; bar k is NEEDED to load the
plate band it opens (Iron: 100-140 LB, Titanium: 160-180, Ember: 200-220, Frost Prism: 240). Its EXP bonus is added
like gear (additive with boosts). Prints each plate's minute with and without bars, and each bar's minute."""
import math, sys
import number_curve_sim as N
import plate_gate_total_exp as P

BAR_NAMES = ["Iron", "Titanium", "Ember", "Frost Prism"]
NEEDS = {1: 1, 4: 2, 6: 3, 8: 4}           # plate tier -> bar tier it needs

def run(prices, bonus, minutes=2600, dt=0.05, speed=False):
    F = N.calibrate()
    gs3 = [9, 22, 34, 38, 47, 54]
    L, t, spurts, alters, best = 0.0, 0.0, 0, 0, 0.0
    bank, wallet, owned, bar = 0.0, 0.0, 0, 0
    plate_t, bar_t = {}, {}
    gates = [g for g in (140e3, 210e3, 860e3, 2e6, 3.2e6, 4.1e6, 5.2e6, 6.4e6)]
    while t <= minutes:
        gsb = N.GS[spurts - 1][1] if spurts else 1.0
        barb = bonus[bar - 1] if bar else 0.0
        total = 1 + (gsb - 1) + 0.3 + (0 if speed else barb)
        spd = 1 + barb if speed else 1
        dim = N.fade_dim(L) if alters < N.FADE_UNTIL else 1 / (1 + L / 50)
        xp_rep = 34 * N.TEMPO * N.step_gains(L) * total * N.Q * N.gym(best) * N.alter_bonus(alters) * dim
        x = N.xp_to(L) + xp_rep * F * N.REPS_MIN * spd * dt
        cap = gs3[spurts] if spurts < 6 else math.inf
        L = min((-19 + math.sqrt(361 + 4 * x)) / 2, cap)
        if spurts < 6 and L >= gs3[spurts]: spurts += 1
        best = max(best, L)
        wallet += P.coins_rep(L, owned) * N.REPS_MIN * spd * dt
        if alters < 15 and spurts == 6 and L >= N.ALTERS[alters]:
            alters += 1
            keep = (-19 + math.sqrt(361 + 4 * N.KEEP * N.xp_to(L))) / 2
            bank += 18 * (P.shown(L) - P.shown(keep)); L = keep
        top = P.small(bank + 18 * P.shown(L))
        k = owned + 1
        need = NEEDS.get(k, 0)
        if prices and need > bar:                          # the bar first, then the plate
            if wallet >= prices[need - 1] and top >= gates[k - 1] * 0.6:   # shown from 60% of the plate's gate
                wallet -= prices[need - 1]; bar = need; bar_t[need] = t
        elif k <= 8 and wallet >= P.PRICES[k - 1] and top >= gates[k - 1] * P.GATE_SHARE ** 0:
            wallet -= P.PRICES[k - 1]; owned = k; plate_t[k] = t
        t += dt
    return plate_t, bar_t

base, _ = run(None, [0, 0, 0, 0])
def show(prices, bonus, speed):
    pt, bt = run(prices, bonus, speed=speed)
    print("bars", [P.fmt(p) for p in prices], ("REP SPEED" if speed else "EXP"), "bonus", bonus)
    for b in range(1, 5):
        print(f"  {BAR_NAMES[b-1]:11s} bought min {bt.get(b, float('nan')):7.0f}")
    for k in range(1, 9):
        a, c = base.get(k), pt.get(k)
        print(f"  {P.NAMES[k-1]} LB plate: no bars {a:7.0f} min | with bars {round(c):>7} min | {(c-a)/a*100:+.0f}%")
for prices, bonus, speed in [([15e3, 60e3, 150e3, 350e3], [.05, .10, .15, .20], False),
                             ([15e3, 60e3, 150e3, 350e3], [.05, .10, .15, .20], True),
                             ([25e3, 80e3, 200e3, 450e3], [.05, .10, .15, .20], True),
                             ([25e3, 80e3, 200e3, 450e3], [.05, .08, .11, .15], True)]:
    show(prices, bonus, speed)
