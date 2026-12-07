"""GYM ARC LIMITED DROPS sim (7 Dec 2026, store-design; owner: "check blade ball shop, they do limited stocks every
2 weeks and it all gets sold out").
Built on payer_conv_sim with the high-ARPPU calibration (payer_potential 0.0045, wtp_median 700, sigma 1.0; 1,150 new
players/day = ~1,470 DAU), same as limited_sim.py. 42 days (7 Dec -> 18 Jan).
Each drop = its own aura + lift kit, its own global stock (first come first served across all servers), its own sale
window; it ends when the window ends OR the stock is gone. A payer judges every drop on its own (a player who already
bought a drop values the next one x`repeat`). Scarcity lift and appeal are guesses: read the % changes, the sell-out
days and the left-over stock, not the totals.
Honest limits: no cannibalisation of the other offers; no extra visits from "drop day" (real games get a return spike);
traffic flat unless the ads case says so.
Usage: python drops_sim.py
"""
import copy, math, random, sys
sys.argv = ["x"]
import payer_conv_sim as S

S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0, "runs": 40, "scale": 1, "days": 42})


def simulate(m, rng, drops, repeat=0.8):
    act = S.active_curve(m["retention"])
    days, offers = m["days"], m["offers"]
    n = m["new_players_per_day"]
    earned = 0.0
    attempts = [[] for _ in drops]
    payers_day = [set() for _ in range(days)]
    dau = [0] * days
    pid = 0
    for start in range(days):
        for _ in range(n):
            pid += 1
            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"]) if rng.random() < m["payer_potential"] else 0.0
            owned, wants = set(), set()
            for d in range(days - start):
                if rng.random() >= act(d):
                    continue
                day = start + d
                dau[day] += 1
                if wtp <= 0:
                    continue
                for o in offers:
                    if o["kind"] == "once" and o["name"] in owned: continue
                    if d >= o.get("days_open", 999): continue
                    if d == 0 and rng.random() >= o.get("d0_reach", 1.0): continue
                    if o.get("needs") and o["needs"] not in owned: continue
                    if rng.random() >= o["impulse"]: continue
                    if wtp * o["value"] >= o["price"]:
                        earned += o["price"]; payers_day[day].add(pid)
                        if o["kind"] == "once": owned.add(o["name"])
                for i, dr in enumerate(drops):
                    if i in wants or not (dr["from"] <= day < dr["to"]): continue
                    if d == 0 and rng.random() >= dr["d0_reach"]: continue
                    v = dr["value"] * (1 + dr["lift"]) * (repeat if wants else 1.0)
                    if rng.random() < dr["impulse"] and wtp * v >= dr["price"]:
                        wants.add(i); attempts[i].append((day, pid))
    sold, sellout, left = [], [], []
    for i, dr in enumerate(drops):
        a = sorted(attempts[i])
        s = min(len(a), dr["stock"])
        for day, p in a[:s]:
            earned += dr["price"]; payers_day[day].add(p)
        so = a[s - 1][0] - dr["from"] if s and s >= dr["stock"] else None
        sold.append(s); sellout.append(so); left.append(dr["stock"] - s)
    conv = sum(len(payers_day[i]) / dau[i] for i in range(7, days) if dau[i]) / (days - 7)
    return {"earned": earned * m["creator_share"], "sold": sold, "sellout": sellout, "left": left, "conv": conv}


def run(drops, npd=None, repeat=0.8):
    rng = random.Random(7)
    m = copy.deepcopy(S.BASE)
    if npd: m["new_players_per_day"] = npd
    return [simulate(m, rng, drops, repeat) for _ in range(m["runs"])]


q = S.q
D = {"value": 1.4, "impulse": 0.3, "d0_reach": 0.2, "lift": 0.15}


def drop(fr, to, price, stock, **kw):
    x = dict(D); x.update({"from": fr, "to": to, "price": price, "stock": stock}); x.update(kw); return x


SCEN = {
    "A  today: North Star 799 x 500, 30 days, then nothing": [drop(0, 30, 799, 500)],
    "B  North Star 799 x 500 for 42 days (if it ran on)": [drop(0, 42, 799, 500)],
    "C  3 drops / 14 days, 799 x 25 each": [drop(0, 14, 799, 25), drop(14, 28, 799, 25), drop(28, 42, 799, 25)],
    "D  3 drops / 14 days, ladder 799/499/1199 x 25": [drop(0, 14, 799, 25), drop(14, 28, 499, 25), drop(28, 42, 1199, 25)],
    "E  3 drops / 14 days, 799 x 10 each (sells out)": [drop(0, 14, 799, 10), drop(14, 28, 799, 10), drop(28, 42, 799, 10)],
    "F  6 drops / 7 days, 799 x 5 each": [drop(7 * i, 7 * i + 7, 799, 5) for i in range(6)],
    "G  ladder: 299 x 15 mini + 799 x 10 (2 per window)": sum([[drop(t, t + 14, 299, 15, value=1.2), drop(t, t + 14, 799, 10)] for t in (0, 14, 28)], []),
}

base = run([])
be = q([r["earned"] for r in base], .5)
print(f"BASE (no limited at all): earned p50 {be:,.0f} R$ (creator share) / 42 days, payer conv {q([r['conv'] for r in base], .5):.2%}\n")


def show(label, drops, npd=None, repeat=0.8):
    rs = run(drops, npd, repeat)
    e = [r["earned"] / be - 1 for r in rs]
    sold = [sum(r["sold"]) for r in rs]
    per = " | ".join(
        f"{q([r['sold'][i] for r in rs], .5)}/{dr['stock']}"
        + (f" out d{q([r['sellout'][i] for r in rs if r['sellout'][i] is not None], .5)}" if any(r['sellout'][i] is not None for r in rs) else "")
        + f" ({sum(r['sellout'][i] is not None for r in rs)}/{len(rs)})"
        for i, dr in enumerate(drops))
    print(f"{label}\n   +earned p50 {q(e, .5):+.1%} ({q(e, .1):+.0%}..{q(e, .9):+.0%}), limiteds sold p50 {q(sold, .5)}, conv {q([r['conv'] for r in rs], .5):.2%}\n   per drop sold/stock (sell-out day p50, runs that sold out): {per}")


for k, v in SCEN.items():
    show(k, v)
print("\n-- with the owner's ads (assume new players x2 = 2,300/day) --")
show("A  today, ads", SCEN["A  today: North Star 799 x 500, 30 days, then nothing"], npd=2300)
show("E  3 drops x 10, ads", SCEN["E  3 drops / 14 days, 799 x 10 each (sells out)"], npd=2300)
show("E' 3 drops x 20, ads", [drop(0, 14, 799, 20), drop(14, 28, 799, 20), drop(28, 42, 799, 20)], npd=2300)
print("\n-- repeat buyers value the next drop the same (collectors), E --")
show("E  repeat 1.0", SCEN["E  3 drops / 14 days, 799 x 10 each (sells out)"], repeat=1.0)

print("\n-- OWNER FLOOR 100 (7 Dec: 'atleast 100'). North Star 799 x 100 ends Sat 19 Dec (day 12), Drop 2 19 Dec, Drop 3 2 Jan --")
H1 = [drop(0, 12, 799, 100), drop(12, 26, 799, 100), drop(26, 42, 799, 100)]
H2 = H1 + [drop(12, 26, 299, 100, value=1.2), drop(26, 42, 299, 100, value=1.2)]
show("H1 3 drops 799 x 100 (NS 12 days, then 14/16)", H1)
show("H2 H1 + 299 x 100 minis with drops 2 and 3", H2)
show("H1 ads (2,300 new/day)", H1, npd=2300)
show("H2 ads (2,300 new/day)", H2, npd=2300)
show("H1 repeat 1.0", H1, repeat=1.0)
