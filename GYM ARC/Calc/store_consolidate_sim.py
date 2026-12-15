"""Store consolidation revenue sim (15 Dec 2026, money-system part 9; ChatGPT mechanics review 2, P2 via replan).
The robux-revenue-sim skill's model (same retention, payer share, wtp, impulse-and-value buying, DevEx) with two additions
the stock script lacks, because a store cut can only look like a loss without them:
  * covers: owning a bundle counts as owning its parts and the other way round (no double-counted bundle + part sales);
  * attention: each day a would-be payer only looks at ATTENTION random visible offers (None = every offer, as the stock
    script does). A shorter list means each offer is seen more often.
Offer list = what is LIVE in Studio (Config.Monetization, 15 Dec v4056+). Values/impulses follow the earlier
money_rev_after.json calibration; low impulse for items no screen shows (Whey/BCAA/Mass Gainer were already off every shelf).
"""
import math, random, statistics

BASE = dict(days=30, new=1100, ret=dict(d1=0.2, d7=0.06, d30=0.02), minutes=28, premium_share=0.12, prem_rate=0.005,
            us=0.1, dx=0.0038, dx_us=0.0054, share=0.7, payer=0.012, wtp=300, sigma=1.2)

def O(name, kind, price, value, impulse, day=0, covers=()):
    return dict(name=name, kind=kind, price=price, value=value, impulse=impulse, day=day, covers=set(covers))

BEFORE = [
    O("Starter Pack", "once", 79, 2.0, 0.15), O("Premium Pack", "once", 249, 1.5, 0.04, 1),
    O("Auto Rep", "pass", 249, 1.6, 0.05), O("2x EXP", "pass", 249, 1.4, 0.04), O("2x Coins", "pass", 149, 1.2, 0.035),
    O("VIP", "pass", 299, 1.4, 0.03), O("Aura Pack", "pass", 149, 1.1, 0.025, 1), O("Pumped", "pass", 39, 1.5, 0.06),
    O("Auto + 2x EXP", "pass", 399, 1.7, 0.03, 0, ("Auto Rep", "2x EXP")),
    O("VIP + 2x Coins", "pass", 349, 1.5, 0.025, 0, ("VIP", "2x Coins")),
    O("Coins Medium", "repeat", 49, 0.56, 0.039), O("Coins Large", "repeat", 129, 0.62, 0.026, 1),
    O("Coins Huge", "repeat", 349, 0.69, 0.013, 2),
    O("Shake Bundle", "repeat", 49, 0.6, 0.03), O("Server Boost", "repeat", 99, 0.7, 0.02, 1),
    O("DNA x1", "repeat", 99, 0.7, 0.02, 1), O("DNA x3", "repeat", 249, 0.75, 0.015, 1), O("DNA x10", "repeat", 699, 0.8, 0.006, 3),
    O("Aura Rolls 3", "repeat", 75, 0.7, 0.03, 1), O("Aura Rolls 10", "repeat", 199, 0.75, 0.02, 1),
    O("Aura Rolls 50", "repeat", 799, 0.8, 0.006, 3),
    O("Gains Supp x1", "repeat", 19, 0.6, 0.03), O("Gains Supp x5", "repeat", 79, 0.65, 0.012),
    O("Recovery Supp x1", "repeat", 19, 0.55, 0.025), O("Recovery Supp x5", "repeat", 79, 0.6, 0.01),
    O("Pump Supp x1", "repeat", 19, 0.55, 0.025), O("Pump Supp x5", "repeat", 79, 0.6, 0.01),
    O("Whey x1", "repeat", 25, 0.5, 0.004), O("Whey x5", "repeat", 99, 0.55, 0.002),
    O("BCAA x1", "repeat", 25, 0.45, 0.004), O("BCAA x5", "repeat", 99, 0.5, 0.002),
    O("Mass Gainer x1", "repeat", 25, 0.5, 0.004), O("Mass Gainer x5", "repeat", 99, 0.55, 0.002),
    O("Power Hour", "repeat", 45, 0.55, 0.012), O("2x EXP 15 min", "repeat", 15, 0.6, 0.04),
    O("Christmas Pass Premium", "once", 299, 1.3, 0.02, 1), O("Create Crew", "once", 99, 0.9, 0.006, 2),
    O("Skins (6)", "repeat", 199, 0.7, 0.02, 2),
    O("North Star", "once", 499, 1.2, 0.008, 1), O("North Star Gauntlets", "once", 399, 1.1, 0.006, 1),
    O("North Star Pack", "once", 699, 1.3, 0.005, 1, ("North Star", "North Star Gauntlets")),
]
CUT = {"Auto + 2x EXP", "VIP + 2x Coins", "Whey x1", "Whey x5", "BCAA x1", "BCAA x5", "Mass Gainer x1", "Mass Gainer x5",
       "Power Hour"}
AFTER = [o for o in BEFORE if o["name"] not in CUT]

def active_curve(r):
    pts = [(0, 1.0), (1, r["d1"]), (7, r["d7"]), (30, r["d30"])]
    def f(d):
        for (a, x), (b, y) in zip(pts, pts[1:]):
            if d <= b:
                return x * (y / x) ** ((d - a) / (b - a)) if d > a else x
        return r["d30"]
    return f

def sim(offers, attention, seed):
    B = BASE; rng = random.Random(seed); act = active_curve(B["ret"])
    gross = {o["name"]: 0.0 for o in offers}; payers = 0; pm = 0.0; pid = 0
    for start in range(B["days"]):
        for _ in range(B["new"]):
            pid += 1; prem = rng.random() < B["premium_share"]
            wtp = rng.lognormvariate(math.log(B["wtp"]), B["sigma"]) if rng.random() < B["payer"] else 0.0
            owned = set(); paid = False
            for d in range(B["days"] - start):
                if rng.random() >= act(d):
                    continue
                if prem: pm += B["minutes"]
                if wtp <= 0: continue
                seen = [o for o in offers if d >= o["day"] and not (o["kind"] in ("pass", "once") and o["name"] in owned)]
                if attention and len(seen) > attention:
                    seen = rng.sample(seen, attention)
                for o in seen:
                    if o["name"] in owned and o["kind"] != "repeat": continue
                    if o["covers"] and o["covers"] <= owned: continue
                    if rng.random() < o["impulse"] and wtp * o["value"] >= o["price"]:
                        gross[o["name"]] += o["price"]; paid = True
                        if o["kind"] != "repeat":
                            owned.add(o["name"]); owned |= o["covers"]
                            for b in offers:                      # owning every part of a bundle = owning the bundle
                                if b["covers"] and b["covers"] <= owned: owned.add(b["name"])
            payers += paid
    spend = sum(gross.values()); earned = spend * B["share"]
    usd = earned * (B["us"] * B["dx_us"] + (1 - B["us"]) * B["dx"]) + pm * B["prem_rate"] * B["dx"]
    return spend, usd, payers / pid, gross

def run(offers, attention, n=40):
    res = [sim(offers, attention, s) for s in range(n)]
    q = lambda xs, p: sorted(xs)[int(p * (len(xs) - 1))]
    sp = [r[0] for r in res]; us = [r[1] for r in res]; pr = [r[2] for r in res]
    by = {k: statistics.median(r[3][k] for r in res) for k in res[0][3]}
    return q(sp, .1), q(sp, .5), q(sp, .9), q(us, .5), statistics.median(pr), by

if __name__ == "__main__":
    for att in (None, 8):
        label = "every offer seen daily (stock skill model)" if att is None else f"attention: {att} offers a day"
        print(f"\n== {label}")
        for name, offers in (("before", BEFORE), ("after", AFTER)):
            p10, p50, p90, usd, pr, by = run(offers, att)
            print(f"  {name:6} ({len(offers):2} offers): Robux/30d p10 {p10:,.0f}  p50 {p50:,.0f}  p90 {p90:,.0f} | USD p50 {usd:,.0f} | payers {pr*100:.2f}%")
            if att == 8 and name == "after":
                top = sorted(by.items(), key=lambda kv: -kv[1])[:8]
                print("    top offers (p50 R$): " + ", ".join(f"{k} {v:,.0f}" for k, v in top))
