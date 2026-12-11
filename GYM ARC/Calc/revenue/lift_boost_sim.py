"""GYM ARC: a cheap timed boost button on the lift panel (9 Dec 2026, payer-conversion; founder relaying the owner).
Competitor Winter Arc shows MEGA PUMP (9 R$, 2x growth 15 min) on its lift panel. We: "2X EXP 15 MIN" button near AUTO REP.
Price question: 9 vs 15 vs 25 R$.

Model = the tricks_sim base (v2929 levers at their LOW guess) plus:
 - regular payers (the calibrated would-be payers) see the button while lifting and buy it like a consumable:
   kind repeat, value 0.06 (worth ~6% of their budget per buy), impulse 0.12 per active day, d0_reach 0.6
   (hidden the first 3 min / tutorial);
 - MICRO payers: kids who never buy 99+ but will spend a few Robux at the moment of lifting (the reason cheap
   first buys exist). Share of all players micro_p (guess 0.4%..1.0%), their limit lognormal median 15 R$, sigma 0.7.
   After a first micro buy, 10% of them become regular payers (the "first buy opens the wallet" effect, guess);
 - cannibalisation: the GAINS supplement (+60% EXP 30 min, 25 R$) loses some buyers to a cheaper 2X:
   the "DNA / supplements / Titan" impulse x0.85 at 9, x0.92 at 15, x0.97 at 25.
All guesses: read the ORDER and size, not the R$. 16 runs x scale 4: about +-10% noise.
"""
import copy, math, random, sys
sys.argv = ["x"]
import tricks_sim as T
S = T.S
q = S.q
CANNIB = {9: 0.85, 15: 0.92, 25: 0.97}


def simulate(m, rng, price, micro_p):
    act = S.active_curve(m["retention"])
    days, offers, s = m["days"], m["offers"], m["scale"]
    earned = 0.0
    boost_r = 0.0
    payers_day = [set() for _ in range(days)]
    dau = [0] * days
    pid = 0
    peak = m.get("peak", (1, 0))
    after = m.get("after_first", 1.0)
    for start in range(days):
        n = max(1, m["new_players_per_day"] * (peak[0] if start < peak[1] else 1) // s)
        for _ in range(n):
            pid += 1
            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"]) if rng.random() < m["payer_potential"] else 0.0
            micro = 0.0
            if wtp <= 0 and price and rng.random() < micro_p:
                micro = rng.lognormvariate(math.log(15), 0.7)
            owned = set()
            for d in range(days - start):
                if rng.random() >= act(d):
                    continue
                day = start + d
                dau[day] += 1
                if price and (wtp > 0 or micro > 0) and not (d == 0 and rng.random() >= 0.6) and rng.random() < 0.12:
                    limit = wtp * 0.06 if wtp > 0 else micro
                    if limit >= price:
                        earned += price; boost_r += price; payers_day[day].add(pid)
                        if wtp <= 0 and rng.random() < 0.10:
                            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"])
                if wtp <= 0:
                    continue
                has_pass = any(p in owned for p in T.PASSES)
                for o in offers:
                    if o["kind"] == "once" and o["name"] in owned: continue
                    if any(x in owned for x in o.get("blocked_by", ())): continue
                    if d >= o.get("days_open", 999) or d < o.get("from_day", 0): continue
                    if d == 0 and rng.random() >= o.get("d0_reach", 1.0): continue
                    if o.get("needs") and not any(x in owned for x in o["needs"]): continue
                    imp = o["impulse"] * (after if has_pass and o["name"] in T.PASSES else 1.0)
                    if rng.random() >= imp: continue
                    if wtp * o["value"] >= o["price"]:
                        earned += o["price"]; payers_day[day].add(pid)
                        owned.add(o["name"])
                        for g in o.get("grants", ()): owned.add(g)
    conv = sum(len(payers_day[i]) / dau[i] for i in range(7, days) if dau[i]) / (days - 7)
    return {"earned": earned * s * m["creator_share"], "boost": boost_r * s * m["creator_share"], "conv": conv}


def run(price, micro_p, peak=False):
    m = copy.deepcopy(S.BASE)
    T.built(m)
    for x in T.LEVERS: x[2](m)
    if peak: m["peak"] = (5, 21)
    if price: T.o(m, "DNA / supplements / Titan")["impulse"] *= CANNIB[price]
    rng = random.Random(7)
    return [simulate(m, rng, price, micro_p) for _ in range(m["runs"])]


if __name__ == "__main__":
    for peak in (False, True):
        base = run(0, 0, peak)
        be = q([r["earned"] for r in base], .5)
        bc = q([r["conv"] for r in base], .5)
        print(f"\n=== {'AD PEAK (new x5, 21 days)' if peak else 'TODAY'}: no button {be:,.0f} R$ earned / 30 d, payer conv {bc:.2%} ===")
        print(f"  {'price':6} {'micro kids':10} {'total vs none':>22} {'from the button':>16} {'payer conv':>10}")
        for micro_p in (0.004, 0.010):
            for price in (9, 15, 25):
                r = run(price, micro_p, peak)
                e = [x["earned"] / be - 1 for x in r]
                b = q([x["boost"] for x in r], .5)
                c = q([x["conv"] for x in r], .5)
                print(f"  {price:<6} {micro_p:<10.1%} {q(e,.5):+7.1%} ({q(e,.1):+.0%}..{q(e,.9):+.0%}) {b:>12,.0f} R$ {c:>9.2%}")
