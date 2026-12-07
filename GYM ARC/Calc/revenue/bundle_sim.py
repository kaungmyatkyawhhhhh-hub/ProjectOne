"""GYM ARC bundle + entry-pass sim (7 Dec 2026, worker payer-conversion).
Gym League is the #1 reference (owner spent 4k R$ there). Two of its levers, tested on our high-ARPPU calibration
(payer_conv_sim BASE with payer_potential 0.0045, wtp_median 700, sigma 1.0; 1,469 DAU):
 1. an "A + B" pass bundle under the real sum (AUTO REP + 2X EXP: 249 + 249 = 498 -> 349). A player who owns either part
    never sees it; buying it = owning both parts.
 2. a cheap PERMANENT entry pass "PUMPED" (+15% EXP) at 29-39 R$, for everyone (not random, so also restricted players).
    The sim's payer_potential is "who would ever pay", so a cheap pass can only win more if it brings NEW payers: tested
    as +0 / +15 / +30 % more would-be payers (a guess; Gym League / PS99 / Gym Star all lead with a sub-50 permanent pass).
Honest limits: values and impulses are guesses; read the % change and the conversion, not the totals.
Usage: python bundle_sim.py
"""
import copy, math, random, sys
sys.argv = ["x"]
import payer_conv_sim as S

S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0, "runs": 60, "scale": 2})


def simulate(m, rng):
    act = S.active_curve(m["retention"])
    days, offers = m["days"], m["offers"]
    n = max(1, m["new_players_per_day"] // m["scale"])
    s = m["scale"]
    earned, sales = 0.0, {o["name"]: 0 for o in offers}
    payers_day = [set() for _ in range(days)]
    dau = [0] * days
    pid = 0
    for start in range(days):
        for _ in range(n):
            pid += 1
            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"]) if rng.random() < m["payer_potential"] else 0.0
            owned = set()
            for d in range(days - start):
                if rng.random() >= act(d):
                    continue
                day = start + d
                dau[day] += 1
                if wtp <= 0:
                    continue
                for o in offers:
                    if o["kind"] == "once" and o["name"] in owned: continue
                    if any(x in owned for x in o.get("blocked_by", ())): continue
                    if d >= o.get("days_open", 999): continue
                    if d == 0 and rng.random() >= o.get("d0_reach", 1.0): continue
                    if o.get("needs") and o["needs"] not in owned: continue
                    if rng.random() >= o["impulse"]: continue
                    if wtp * o["value"] >= o["price"]:
                        earned += o["price"]; sales[o["name"]] += 1; payers_day[day].add(pid)
                        owned.add(o["name"])
                        for g in o.get("grants", ()): owned.add(g)
    conv = sum(len(payers_day[i]) / dau[i] for i in range(7, days) if dau[i]) / (days - 7)
    return {"earned": earned * s * m["creator_share"], "conv": conv, "sales": {k: v * s for k, v in sales.items()}}


def run(fn):
    m = copy.deepcopy(S.BASE)
    fn(m)
    rng = random.Random(11)
    return [simulate(m, rng) for _ in range(m["runs"])]


q = S.q
base = run(lambda m: None)
be, bc = q([r["earned"] for r in base], .5), q([r["conv"] for r in base], .5)
print(f"BASE: earned p50 {be:,.0f} / 30 days, payer conv {bc:.2%}\n")


def case(label, fn, show=()):
    rs = run(fn)
    e = [r["earned"] / be - 1 for r in rs]
    c = q([r["conv"] for r in rs], .5)
    extra = "  ".join(f"{k} {q([r['sales'][k] for r in rs], .5):.0f}" for k in show)
    print(f"{label:60} earned {q(e,.5):+6.1%} ({q(e,.1):+.0%}..{q(e,.9):+.0%})  conv {c:.2%} (x{c/bc:.2f})  {extra}")


def bundle(price, value=2.3, impulse=0.2):
    def f(m):
        m["offers"].append({"name": "AutoRep+2xEXP", "kind": "once", "price": price, "value": value, "impulse": impulse,
                            "d0_reach": 0.3, "blocked_by": ("Auto Rep 249", "2x EXP 249"), "grants": ("Auto Rep 249", "2x EXP 249")})
    return f


print("-- 1. AUTO REP + 2X EXP bundle (real sum 498) --")
for p in (299, 349, 399):
    case(f"bundle {p}", bundle(p), show=("AutoRep+2xEXP", "Auto Rep 249", "2x EXP 249"))
case("bundle 349, low appeal (value 1.9)", bundle(349, 1.9), show=("AutoRep+2xEXP",))
case("bundle 349, low reach (impulse 0.1)", bundle(349, impulse=0.1), show=("AutoRep+2xEXP",))


def pumped(price, new_payers):
    def f(m):
        m["payer_potential"] *= 1 + new_payers
        m["offers"].insert(0, {"name": "PUMPED", "kind": "once", "price": price, "value": 0.6, "impulse": 0.5, "d0_reach": 0.35})
    return f


print("\n-- 2. PUMPED entry pass (+15% EXP, permanent) --")
for p in (29, 39):
    for np_ in (0.0, 0.15, 0.30):
        case(f"PUMPED {p}, +{np_:.0%} new would-be payers", pumped(p, np_), show=("PUMPED",))
print("\n-- both --")
case("PUMPED 29 (+15% new payers) + bundle 349", lambda m: (pumped(29, 0.15)(m), bundle(349)(m)), show=("PUMPED", "AutoRep+2xEXP"))
