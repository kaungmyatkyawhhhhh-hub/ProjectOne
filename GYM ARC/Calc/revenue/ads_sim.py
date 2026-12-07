"""GYM ARC: the owner's 300 USD ad push (7 Dec 2026, worker payer-conversion). Today's DAU (1,469) is BEFORE ads.
How many extra players 300 USD buys is a guess: Roblox sponsored-experience cost per play varies a lot, so three cases:
  0.30 USD a play -> 1,000 plays;  0.10 -> 3,000;  0.03 -> 10,000.  Spread over 7 days (ads run as a burst).
Ad players are new players with somewhat worse retention (d1 x0.8 of ours: a guess) and the same payer chance.
Questions: does the 25-copy North Star sell out with ads? What do PUMPED 39 + the AUTO + 2X EXP bundle add with ads?
Honest limits as in limited_sim / bundle_sim (no cannibalisation, guessed values). Usage: python ads_sim.py
"""
import copy, math, random, sys
sys.argv = ["x"]
import payer_conv_sim as S

S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0, "runs": 40, "scale": 1})
LIM = {"price": 799, "stock": 500, "value": 1.4, "impulse": 0.3, "d0_reach": 0.2, "lift": 0.15}


def simulate(m, rng, ad_total, lim, extra_offers, burst_days=7):
    act = S.active_curve(m["retention"])
    ad_ret = dict(m["retention"]); ad_ret = {k: v * 0.8 for k, v in ad_ret.items()}
    act_ad = S.active_curve(ad_ret)
    days = m["days"]
    offers = m["offers"] + extra_offers
    earned, attempts = 0.0, []
    sales = {}
    pid = 0
    for start in range(days):
        n = m["new_players_per_day"] + (ad_total // burst_days if start < burst_days else 0)
        n_ad = ad_total // burst_days if start < burst_days else 0
        for i in range(n):
            pid += 1
            curve = act_ad if i < n_ad else act
            wtp = rng.lognormvariate(math.log(m["wtp_median"]), m["wtp_sigma"]) if rng.random() < m["payer_potential"] else 0.0
            if wtp <= 0:
                continue  # (non-payers only matter for DAU, not needed here)
            owned, wants = set(), False
            for d in range(days - start):
                if rng.random() >= curve(d):
                    continue
                day = start + d
                for o in offers:
                    if o["kind"] == "once" and o["name"] in owned: continue
                    if any(x in owned for x in o.get("blocked_by", ())): continue
                    if d >= o.get("days_open", 999): continue
                    if d == 0 and rng.random() >= o.get("d0_reach", 1.0): continue
                    if o.get("needs") and o["needs"] not in owned: continue
                    if rng.random() >= o["impulse"]: continue
                    if wtp * o["value"] >= o["price"]:
                        earned += o["price"]; sales[o["name"]] = sales.get(o["name"], 0) + 1
                        owned.add(o["name"])
                        for g in o.get("grants", ()): owned.add(g)
                if lim and not wants and not (d == 0 and rng.random() >= lim["d0_reach"]):
                    if rng.random() < lim["impulse"] and wtp * lim["value"] * (1 + lim["lift"]) >= lim["price"]:
                        wants = True; attempts.append(day)
    attempts.sort()
    sold, sellout = 0, None
    for day in attempts:
        if sold >= lim["stock"]: sellout = day; break
        sold += 1; earned += lim["price"]
    return {"earned": earned * m["creator_share"], "sold": sold, "sellout": sellout, "sales": sales}


PUMPED = {"name": "PUMPED", "kind": "once", "price": 39, "value": 0.6, "impulse": 0.5, "d0_reach": 0.35}
BUNDLE = {"name": "AutoRep+2xEXP", "kind": "once", "price": 349, "value": 2.3, "impulse": 0.2, "d0_reach": 0.3,
          "blocked_by": ("Auto Rep 249", "2x EXP 249"), "grants": ("Auto Rep 249", "2x EXP 249")}

q = S.q
base = None
print(f"{'case':46} {'North Star sold p10-p50-p90':>28} {'sell-out day':>16} {'earned 30 d p50':>16} {'vs no-ads':>10}")
results = {}
for label, ads, extra in [("no ads (today)", 0, []), ("ads 1,000 plays", 1000, []), ("ads 3,000 plays", 3000, []),
                          ("ads 10,000 plays", 10000, []),
                          ("no ads + PUMPED 39 + bundle 349", 0, [PUMPED, BUNDLE]),
                          ("ads 3,000 + PUMPED 39 + bundle 349", 3000, [PUMPED, BUNDLE])]:
    m = copy.deepcopy(S.BASE)
    rng = random.Random(5)
    rs = [simulate(m, rng, ads, LIM, copy.deepcopy(extra)) for _ in range(m["runs"])]
    sold = [r["sold"] for r in rs]
    so = [r["sellout"] for r in rs if r["sellout"] is not None]
    e = q([r["earned"] for r in rs], .5)
    if base is None: base = e
    so_txt = f"{q(so,.5)} ({len(so)}/{len(rs)})" if so else "never"
    print(f"{label:46} {q(sold,.1):>10}-{q(sold,.5):>3}-{q(sold,.9):>3}        {so_txt:>16} {e:>16,.0f} {e/base-1:>+9.0%}")

print("\n=== PEAK LIKE BEFORE (owner: 5k+ R$/day with 150 USD of ads, died after 3 weeks): new players x5 for 21 days ===")
for label, extra in [("peak, today's offers", []), ("peak + PUMPED 39 + bundle 349", [PUMPED, BUNDLE])]:
    m = copy.deepcopy(S.BASE); m["runs"] = 20
    rng = random.Random(9)
    rs = [simulate(m, rng, m["new_players_per_day"] * 4 * 21, LIM, copy.deepcopy(extra), 21) for _ in range(m["runs"])]
    sold = [r["sold"] for r in rs]; e = q([r["earned"] for r in rs], .5)
    print(f"{label:46} North Star sold {q(sold,.1)}-{q(sold,.5)}-{q(sold,.9)} of 500   earned 30 d p50 {e:,.0f} ({e/base-1:+.0%} vs no ads)")
