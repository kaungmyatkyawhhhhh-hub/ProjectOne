"""GYM ARC payer-conversion sim (7 Dec 2026). Built on the robux-revenue-sim skill's model (revenue_sim.py), with:
 - Roblox's payer conversion = paying users that day / DAU (averaged over days), like the Creator Hub shows it;
 - per-offer SALES counts (to calibrate against the real 28-day item list);
 - day-0 reach: on a player's first day an offer is only seen by the share who play long enough (`d0_reach`);
 - first_buy_value: a multiplier on the worth of a player's FIRST purchase (a first-purchase bonus);
 - starter pack `days_open` (the 30-minute window = only day 0 for most players).
Usage: python payer_conv_sim.py  (prints base calibration + what-ifs)
"""
import copy, math, random, json, sys

BASE = {
    "days": 30, "new_players_per_day": 1150,  # 1,150 new/day gives the real 7-day DAU 1,469 with these retention numbers
    "retention": {"d1": 0.071, "d7": 0.0136, "d30": 0.0024},
    "creator_share": 0.7,
    "payer_potential": 0.0065, "wtp_median": 330, "wtp_sigma": 1.15,
    "first_buy_value": 1.0,
    "runs": 100, "scale": 4, "seed": 7,
    # impulse = daily chance a would-be payer meets the offer in a buyable moment; d0_reach = share of day-0 players who get there
    "offers": [
        {"name": "Starter Pack 29", "kind": "once", "price": 29, "value": 2.0, "impulse": 0.6, "d0_reach": 0.22, "days_open": 1},
        {"name": "Endless Stamina / Refill", "kind": "repeat", "price": 49, "value": 0.55, "impulse": 0.2, "d0_reach": 0.5},
        {"name": "Auto Rep 249", "kind": "once", "price": 249, "value": 1.8, "impulse": 0.25, "d0_reach": 0.5},
        {"name": "VIP 299", "kind": "once", "price": 299, "value": 1.6, "impulse": 0.26, "d0_reach": 0.3},
        {"name": "2x EXP 249", "kind": "once", "price": 249, "value": 1.3, "impulse": 0.14, "d0_reach": 0.3},
        {"name": "Extra Trainer 99/149", "kind": "once", "price": 99, "value": 0.8, "impulse": 0.26, "d0_reach": 0.2},
        {"name": "Premium Pack 199", "kind": "once", "price": 199, "value": 1.5, "impulse": 0.24, "d0_reach": 0.0},
        {"name": "Coins packs", "kind": "repeat", "price": 120, "value": 0.6, "impulse": 0.2, "d0_reach": 0.2},
        {"name": "DNA / supplements / Titan", "kind": "repeat", "price": 150, "value": 0.6, "impulse": 0.6, "d0_reach": 0.1},
        {"name": "Skins + Aura Pack", "kind": "once", "price": 220, "value": 0.9, "impulse": 0.3, "d0_reach": 0.0},
    ],
}
# real 28-day sales (Creator Hub, 4 Dec snapshot) scaled to this traffic (28-day DAU 3,014 -> 7-day 1,469: x0.49), per 30 days
REAL_SALES_30D = {"Starter Pack 29": 55, "Endless Stamina / Refill": 55, "Auto Rep 249": 47, "VIP 299": 38 + 6,
                  "2x EXP 249": 21, "Extra Trainer 99/149": 46, "Premium Pack 199": 23, "Coins packs": 25,
                  "DNA / supplements / Titan": 60, "Skins + Aura Pack": 21}
REAL_SCALE = 1469 / 3014 * 30 / 28


def active_curve(ret):
    pts = [(1, ret["d1"]), (7, ret["d7"]), (30, ret["d30"])]
    def f(d):
        if d == 0: return 1.0
        if d <= 7: (a, ra), (b, rb) = pts[0], pts[1]
        else: (a, ra), (b, rb) = pts[1], pts[2]
        k = math.log(rb / ra) / math.log(b / a)
        return ra * (d / a) ** k
    return f


def simulate(m, rng):
    act = active_curve(m["retention"])
    days, offers = m["days"], m["offers"]
    n = max(1, m["new_players_per_day"] // m["scale"])
    gross = {o["name"]: 0.0 for o in offers}
    sales = {o["name"]: 0 for o in offers}
    dau = [0] * days
    payers_day = [set() for _ in range(days)]
    payers = set()
    pid = 0
    for start in range(days):
        for _ in range(n):
            pid += 1
            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"]) if rng.random() < m["payer_potential"] else 0.0
            owned, bought_any = set(), False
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
                    if d < o.get("from_day", 0): continue
                    if d == 0 and rng.random() >= o.get("d0_reach", 1.0): continue
                    if o.get("needs") and o["needs"] not in owned: continue
                    if rng.random() >= o["impulse"]: continue
                    worth = wtp * o["value"] * (m["first_buy_value"] if not bought_any else 1.0)
                    if worth >= o["price"]:
                        gross[o["name"]] += o["price"]; sales[o["name"]] += 1
                        bought_any = True
                        payers.add(pid); payers_day[day].add(pid)
                        if o["kind"] == "once": owned.add(o["name"])
    s = m["scale"]
    spend = sum(gross.values())
    conv = sum(len(payers_day[i]) / dau[i] for i in range(7, days) if dau[i]) / (days - 7)  # skip warm-up days
    return {"spend": spend * s, "earned": spend * s * m["creator_share"], "conv": conv,
            "arppu": spend / len(payers) if payers else 0, "dau": sum(dau[7:]) * s / (days - 7),
            "sales": {k: v * s for k, v in sales.items()}}


def run(m):
    rng = random.Random(m["seed"])
    return [simulate(m, rng) for _ in range(m["runs"])]


def q(vals, p):
    v = sorted(vals); return v[min(len(v) - 1, int(p * len(v)))]


def summary(name, rs, base=None):
    e = [r["earned"] for r in rs]; c = [r["conv"] for r in rs]
    line = (f"{name:58} earned p50 {q(e,.5):>8,.0f} (p10 {q(e,.1):>7,.0f} - p90 {q(e,.9):>7,.0f})  "
            f"payer conv p50 {q(c,.5):.2%} ({q(c,.1):.2%}-{q(c,.9):.2%})")
    if base:
        be = q([r["earned"] for r in base], .5); bc = q([r["conv"] for r in base], .5)
        line += f"  | vs base: earned {q(e,.5)/be-1:+.0%}, conv x{q(c,.5)/bc:.2f}"
    print(line)
    return line


def offer(m, name):
    for o in m["offers"]:
        if o["name"] == name: return o
    raise KeyError(name)


def whatifs():
    out = []
    base = copy.deepcopy(BASE)
    rb = run(base)
    print("CALIBRATION (sim vs real sales per 30 days at today's traffic):")
    for k, real in REAL_SALES_30D.items():
        sim = q([r["sales"][k] for r in rb], .5)
        print(f"  {k:30} sim {sim:6.0f}   real ~{real * REAL_SCALE:5.0f}")
    print(f"  ARPPU (30-day) sim p50 {q([r['arppu'] for r in rb], .5):.0f}  real 194-248; DAU sim {q([r['dau'] for r in rb], .5):.0f} real 1,469")
    out.append(summary("0 BASE (today, v2872)", rb))

    def test(label, fn, low_high=None):
        m = copy.deepcopy(BASE); fn(m)
        rs = run(m); out.append(summary(label, rs, rb)); return rs

    # A. Starter Pack: always on sale until bought (no 30-min window) + one calm card at a happy moment (after Growth Spurt 2, ~min 10)
    def starter_open(m, imp=0.6, reach=0.25):
        o = offer(m, "Starter Pack 29"); o["days_open"] = 999; o["impulse"] = imp; o["d0_reach"] = reach
        offer(m, "Premium Pack 199")["needs"] = "Starter Pack 29"
    test("A  Starter open until bought + happy-moment card (mid)", lambda m: starter_open(m))
    test("A- Starter open until bought, card (low guess)", lambda m: starter_open(m, 0.4, 0.15))
    test("A+ Starter open until bought, card (high guess)", lambda m: starter_open(m, 0.8, 0.35))
    # B. First-purchase bonus (any first Robux buy gives a free extra: + trainer roll, title): first buy worth x1.3
    test("B  First-purchase bonus (first buy feels x1.3)", lambda m: m.__setitem__("first_buy_value", 1.3))
    test("B- First-purchase bonus (x1.15)", lambda m: m.__setitem__("first_buy_value", 1.15))
    # C. Cheap-entry need moments: coin-short card logged + 5 R$ refill/coins seen more on day 0
    def cheap(m):
        offer(m, "Endless Stamina / Refill")["impulse"] = 0.3; offer(m, "Coins packs")["impulse"] = 0.3
    test("C  Need-moment cheap entry seen more (refill, coins)", cheap)
    # D. Store hero shows the Starter Pack first to non-buyers (it already takes turns) -> part of A
    # E. Starter at 49 instead of 29 (with A)
    def a49(m):
        starter_open(m); offer(m, "Starter Pack 29")["price"] = 49
    test("E  A + Starter Pack at 49", a49)
    test("AB A + B together", lambda m: (starter_open(m), m.__setitem__("first_buy_value", 1.3)))
    test("ABC A + B + C", lambda m: (starter_open(m), m.__setitem__("first_buy_value", 1.3), cheap(m)))
    test("ABC low guesses", lambda m: (starter_open(m, 0.4, 0.15), m.__setitem__("first_buy_value", 1.15)))
    test("ABC high guesses", lambda m: (starter_open(m, 0.8, 0.35), m.__setitem__("first_buy_value", 1.4), cheap(m)))
    # Playtime: 9 -> 15 min means more players reach the moments on day 0 (the playtime worker's lever)
    def longer(m):
        for o in m["offers"]: o["d0_reach"] = min(1.0, o.get("d0_reach", 1) * 1.6)
        m["retention"]["d1"] = 0.085
    test("P  playtime push only (day-0 reach x1.6, D1 8.5%)", longer)
    test("P+ABC playtime push + A + B + C", lambda m: (longer(m), starter_open(m, 0.6, 0.4), m.__setitem__("first_buy_value", 1.3), cheap(m)))
    test("X  build (A+B+C) + more kids become payers x1.15 (assumption)", lambda m: (starter_open(m), m.__setitem__("first_buy_value", 1.3), cheap(m), m.__setitem__("payer_potential", m["payer_potential"] * 1.15)))
    test("X+ build + more payers x1.35 (assumption, Roblox's starter guidance band)", lambda m: (starter_open(m), m.__setitem__("first_buy_value", 1.3), cheap(m), m.__setitem__("payer_potential", m["payer_potential"] * 1.35)))
    test("X+P build + payers x1.25 + playtime push", lambda m: (longer(m), starter_open(m, 0.6, 0.4), m.__setitem__("first_buy_value", 1.3), cheap(m), m.__setitem__("payer_potential", m["payer_potential"] * 1.25)))
    return out


if __name__ == "__main__":
    lines = whatifs()
