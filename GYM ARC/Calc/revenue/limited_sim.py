"""GYM ARC LIMITED item sim (7 Dec 2026, worker payer-conversion).
A cosmetic aura with a REAL global stock (one number across every server). Built on payer_conv_sim (high-ARPPU
calibration: payer_potential 0.0045, wtp_median 700, sigma 1.0; 1,469 DAU). The stock is shared: sales are taken in day
order and stop at the stock. Questions: what stock size sells out inside the event (to 6 Jan, ~30 days) so the counter
really moves, what price, and how much it adds.
Honest limits: a limited buy does not use up the player's budget for other offers (no cannibalisation; real games see
some), scarcity_lift is a guess (0 / +15% / +30% extra worth for a real limited), and the item's appeal (`value`) is a
guess. Read the % changes and the sell-out day, not the totals.
Usage: python limited_sim.py
"""
import copy, math, random, sys
sys.argv = ["x"]
import payer_conv_sim as S

S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0, "runs": 40, "scale": 1})  # scale 1: every unit counts (small stocks)


def simulate(m, rng, lim):
    act = S.active_curve(m["retention"])
    days, offers = m["days"], m["offers"]
    n = max(1, m["new_players_per_day"] // m["scale"])
    s = m["scale"]
    earned = 0.0
    attempts = []  # (day, pid) that would buy the limited
    payers_day = [set() for _ in range(days)]
    dau = [0] * days
    pid = 0
    for start in range(days):
        for _ in range(n):
            pid += 1
            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"]) if rng.random() < m["payer_potential"] else 0.0
            owned, wants_lim = set(), False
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
                if lim and not wants_lim and day >= lim.get("from_day", 0):
                    if d == 0 and rng.random() >= lim["d0_reach"]: continue
                    if rng.random() < lim["impulse"] and wtp * lim["value"] * (1 + lim["lift"]) >= lim["price"]:
                        wants_lim = True; attempts.append((day, pid))
    # the global stock: first come, first served (attempts are per 1/scale of players, so each counts `scale` units)
    attempts.sort()
    sold, sellout_day = 0, None
    for day, p in attempts:
        if lim and sold + s > lim["stock"]:
            sellout_day = day; break
        sold += s; earned += lim["price"]; payers_day[day].add(p)
    conv = sum(len(payers_day[i]) / dau[i] for i in range(7, days) if dau[i]) / (days - 7)
    return {"earned": earned * s * m["creator_share"], "sold": sold, "sellout": sellout_day,
            "conv": conv, "lim_earned": sold * (lim["price"] if lim else 0) * m["creator_share"]}


def run(lim):
    rng = random.Random(7)
    m = copy.deepcopy(S.BASE)
    return [simulate(m, rng, lim) for _ in range(m["runs"])]


q = S.q
base = run(None)
be = q([r["earned"] for r in base], .5)
bc = q([r["conv"] for r in base], .5)
print(f"BASE (no limited): earned p50 {be:,.0f} / 30 days, payer conv {bc:.2%}\n")
print(f"{'case':52} {'sold p10-p50-p90':>20} {'sell-out day p50':>16} {'+earned p50 (p10..p90)':>26} {'conv':>7}")
rows = []
def case(label, **kw):
    lim = {"price": 799, "stock": 250, "value": 1.4, "impulse": 0.3, "d0_reach": 0.2, "lift": 0.15, "from_day": 0}
    lim.update(kw)
    rs = run(lim)
    sold = [r["sold"] for r in rs]
    so = [r["sellout"] for r in rs if r["sellout"] is not None]
    so_txt = f"{q(so,.5)} ({len(so)}/{len(rs)} runs)" if so else "never"
    e = [r["earned"] / be - 1 for r in rs]
    c = q([r["conv"] for r in rs], .5)
    line = f"{label:52} {q(sold,.1):>5}-{q(sold,.5):>4}-{q(sold,.9):>4}      {so_txt:>16}   {q(e,.5):+6.1%} ({q(e,.1):+.0%}..{q(e,.9):+.0%})  {c:.2%}"
    print(line); rows.append(line)

print("-- stock size (799 R$, mid appeal, +15% scarcity lift) --")
for st in (10, 15, 25, 50, 2000):
    case(f"stock {st}", stock=st)
print("-- price (stock 25) --")
for p in (499, 799, 1199):
    case(f"price {p} x 25", price=p, stock=25)
print("-- appeal guesses (799 x 25) --")
case("low appeal (value 1.1, no lift)", value=1.1, lift=0.0, stock=25)
case("high appeal (value 1.8, +30% lift)", value=1.8, lift=0.30, stock=25)
print("-- shown only in the event shop + Store (impulse 0.15) --")
case("799 x 25, low reach", impulse=0.15, stock=25)
