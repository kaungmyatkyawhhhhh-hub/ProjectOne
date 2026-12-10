"""Upgradeable bars v2 (founder 10 Dec: NO plate gate; bars only make reps faster). Same timeline as bars_economy.py.
Policy: the kid buys the next plate as soon as it can (coins + EXP gate, as live). A bar is bought when its coins are
there AND it would not delay the next plate (wallet - bar price >= 0 and the plate isn't affordable yet), once the
shop sells it: the plate before its band is owned (Config/Bars openAt = 0 / 3 / 5 / 7 plates owned). Reports how much EARLIER plates arrive vs no bars."""
import math
import number_curve_sim as N
import plate_gate_total_exp as P
BAR_NAMES = ["Iron", "Titanium", "Ember", "Frost Prism"]
SHOW_AT = {1: 1, 2: 4, 3: 6, 4: 8}         # bar -> plate tier whose gate it is shown near
GATES = (140e3, 210e3, 860e3, 2e6, 3.2e6, 4.1e6, 5.2e6, 6.4e6)
def run(prices, speed, minutes=2600, dt=0.05):
    F = N.calibrate()
    gs3 = [9, 22, 34, 38, 47, 54]
    L, t, spurts, alters, best = 0.0, 0.0, 0, 0, 0.0
    bank, wallet, owned, bar = 0.0, 0.0, 0, 0
    plate_t, bar_t = {}, {}
    while t <= minutes:
        gsb = N.GS[spurts - 1][1] if spurts else 1.0
        spd = 1 + (speed[bar - 1] if bar else 0)
        total = 1 + (gsb - 1) + 0.3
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
        if k <= 8 and wallet >= P.PRICES[k - 1] and top >= GATES[k - 1]:
            wallet -= P.PRICES[k - 1]; owned = k; plate_t[k] = t
        b = bar + 1
        if prices and b <= 4 and owned >= SHOW_AT[b] - 1 and wallet >= prices[b - 1]:
            wallet -= prices[b - 1]; bar = b; bar_t[b] = t
        t += dt
    return plate_t, bar_t
if __name__ == "__main__":
    base, _ = run(None, [0] * 4)
    pt, bt = run([15e3, 60e3, 150e3, 350e3], [.05, .10, .15, .20])
    for b in range(1, 5): print(f"  BAR {BAR_NAMES[b-1]:11s} bought min {bt.get(b, float('nan')):7.0f}")
    for k in range(1, 9):
        a, c = base[k], pt[k]
        print(f"  {P.NAMES[k-1]} LB plate: no bars {a:7.0f} min | with bars {c:7.0f} min | {(c-a)/a*100:+.1f}%")
