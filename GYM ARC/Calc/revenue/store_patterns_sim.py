"""GYM ARC: which of Winter Arc's Store patterns fit us, and at what price (9 Dec 2026, payer-conversion, PROPOSAL only).
Base = tricks_sim (v2929 levers at their LOW guess) + the lift boost at 15 R$ (lift_boost_sim, micro kids 0.7%).
Each pattern is added ALONE to that base; prices are swept. Guesses: read the order and size, not the R$.
16 runs x scale 4: about +-10-20% noise on totals.

Patterns:
 A. Plate skins on your bar (everyone in the gym sees them): kind once, value 0.9, impulse 0.25 (seen on others' bars too)
 B. "Every pass" bundle as the anchor (only offered to players who own none of the passes yet: honest price): once,
    value 2.6 (worth ~1,260 R$ of passes), impulse 0.05; the anchor makes single passes look cheaper: their value x1.05
 C. Micro FULL PUMP (fills the PUMP bar now -> PUMPED x2 right away, our own system): repeat, micro kids like the lift boost,
    regular payers value 0.03, impulse 0.10; it shares the same micro kids as the lift boost (half of them already spent)
 D. Christmas season pass (CANE PASS: points = candy canes you already earn, 40 levels to 6 Jan, a real free row, premium
    row): premium once, value 1.6, impulse 0.3, open 28 days; +1 level 49 / +5 levels 199 skips (repeat, needs premium,
    value 0.25, impulse 0.06). The HOLIDAY PASS (399, x2 canes) is folded in: premium owners keep it / it becomes premium.
"""
import copy, math, random, sys
sys.argv = ["x"]
import tricks_sim as T
import lift_boost_sim as L
S = T.S
q = S.q

SINGLE = ("Auto Rep 249", "VIP 299", "2x EXP 249", "PUMPED 39")


def base(m):
    for x in T.LEVERS: x[2](m)


def plate_skins(price):
    def f(m):
        m["offers"].append({"name": "Plate skin", "kind": "once", "price": price, "value": 0.9, "impulse": 0.25, "d0_reach": 0.1})
    return f


def everything(price):
    def f(m):
        for o in m["offers"]:
            if o["name"] in SINGLE: o["value"] *= 1.05
        m["offers"].append({"name": "Everything bundle", "kind": "once", "price": price, "value": 2.6, "impulse": 0.05, "d0_reach": 0.0,
                            "blocked_by": SINGLE, "grants": SINGLE})
    return f


def season(price, skips=True):
    def f(m):
        m["offers"].append({"name": "Cane Pass premium", "kind": "once", "price": price, "value": 1.6, "impulse": 0.3, "d0_reach": 0.2, "days_open": 28})
        if skips:
            m["offers"].append({"name": "Level skip 49", "kind": "repeat", "price": 49, "value": 0.25, "impulse": 0.06, "d0_reach": 0.0,
                                "needs": ("Cane Pass premium",), "days_open": 28})
    return f


def run(fn, peak=False, micro_extra=0.0, micro_price=0):
    m = copy.deepcopy(S.BASE)
    T.built(m)
    base(m)
    if peak: m["peak"] = (5, 21)
    T.o(m, "DNA / supplements / Titan")["impulse"] *= L.CANNIB[15]
    fn(m)
    rng = random.Random(7)
    out = [L.simulate(m, rng, 15, 0.007) for _ in range(m["runs"])]
    if micro_price:  # C: a second micro item on the same kids: about half the lift boost's extra, at its own price
        r2 = random.Random(11)
        for r in out:
            r["earned"] += r["boost"] * 0.5 * (micro_price / 15) * (1.0 if micro_price <= 9 else 0.7) * r2.uniform(0.7, 1.3)
    return out


if __name__ == "__main__":
    for peak in (False, True):
        b = q([r["earned"] for r in run(lambda m: None, peak)], .5)
        print(f"\n=== {'AD PEAK (new x5, 21 days)' if peak else 'TODAY'}: base (v2929 levers + lift boost 15) {b:,.0f} R$ earned / 30 d ===")
        rows = [("A plate skins", p, plate_skins(p), 0) for p in (49, 99, 149)] \
            + [("B every-pass bundle", p, everything(p), 0) for p in (799, 999, 1299)] \
            + [("C micro FULL PUMP", p, (lambda m: None), p) for p in (5, 9)] \
            + [("D Cane Pass premium", p, season(p), 0) for p in (199, 299, 399)] \
            + [("D Cane Pass, no skips", 299, season(299, False), 0)]
        for name, p, fn, mp in rows:
            e = [r["earned"] / b - 1 for r in run(fn, peak, micro_price=mp)]
            print(f"  {name:24} {p:>5} R$  {q(e,.5):+6.1%} ({q(e,.1):+.0%}..{q(e,.9):+.0%})")
