"""GYM ARC: rank the honest psychology levers (7 Dec 2026, worker payer-conversion).
Founder/owner ask: "use the best psychological tricks and marketing" = every lever on the Gym League study's USE and
USE CAREFULLY lists, never the NEVER list (fake timers/stock/old prices, paid random without odds, blocking free play,
first-session pressure, shaming).
Base = our high-ARPPU calibration (payer_potential 0.0045, wtp_median 700, sigma 1.0; 1,150 new/day ~ 1,469 DAU)
+ the things already built (PUMPED 39, AUTO+2X EXP bundle 349, North Star limited 799).
Each lever = a LOW and a HIGH guess of what it changes in the sim (reach, value, new payers, a new offer). The guesses
come from the study (Gym League / PS99 / Gym Star use each one) and are NOT measured: read the RANK and the size class,
not the Robux. The real check is the in-game Offer_Shown / Offer_Tapped / bought analytics after release.
Also run at the ad peak (new players x5 for 21 days), the case the owner cares about.
Usage: python tricks_sim.py
"""
import copy, math, random, sys
sys.argv = ["x"]
import payer_conv_sim as S

S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0, "runs": 16, "scale": 4})
PASSES = ("Auto Rep 249", "VIP 299", "2x EXP 249", "PUMPED 39", "AutoRep+2xEXP 349", "VIP+2xCoins")


def built(m):
    m["offers"].insert(0, {"name": "PUMPED 39", "kind": "once", "price": 39, "value": 0.6, "impulse": 0.5, "d0_reach": 0.35})
    m["payer_potential"] *= 1.15
    m["offers"].append({"name": "AutoRep+2xEXP 349", "kind": "once", "price": 349, "value": 2.3, "impulse": 0.2, "d0_reach": 0.3,
                        "blocked_by": ("Auto Rep 249", "2x EXP 249"), "grants": ("Auto Rep 249", "2x EXP 249")})
    m["offers"].append({"name": "North Star 799", "kind": "once", "price": 799, "value": 0.7, "impulse": 0.05, "d0_reach": 0.0})


def simulate(m, rng):
    act = S.active_curve(m["retention"])
    days, offers = m["days"], m["offers"]
    s = m["scale"]
    earned = 0.0
    payers_day = [set() for _ in range(days)]
    dau = [0] * days
    pid = 0
    peak = m.get("peak", (1, 0))
    after = m.get("after_first", 1.0)  # reach multiplier on passes once the player owns one (ladder / shelf)
    for start in range(days):
        n = max(1, m["new_players_per_day"] * (peak[0] if start < peak[1] else 1) // s)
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
                has_pass = any(p in owned for p in PASSES)
                for o in offers:
                    if o["kind"] == "once" and o["name"] in owned: continue
                    if any(x in owned for x in o.get("blocked_by", ())): continue
                    if d >= o.get("days_open", 999) or d < o.get("from_day", 0): continue
                    if d == 0 and rng.random() >= o.get("d0_reach", 1.0): continue
                    if o.get("needs") and not any(x in owned for x in o["needs"]): continue
                    imp = o["impulse"] * (after if has_pass and o["name"] in PASSES else 1.0)
                    if rng.random() >= imp: continue
                    if wtp * o["value"] >= o["price"]:
                        earned += o["price"]; payers_day[day].add(pid)
                        owned.add(o["name"])
                        for g in o.get("grants", ()): owned.add(g)
    conv = sum(len(payers_day[i]) / dau[i] for i in range(7, days) if dau[i]) / (days - 7)
    return {"earned": earned * s * m["creator_share"], "conv": conv}


def run(fn, peak=False):
    m = copy.deepcopy(S.BASE)
    built(m)
    if peak: m["peak"] = (5, 21)
    fn(m)
    rng = random.Random(7)
    return [simulate(m, rng) for _ in range(m["runs"])]


def o(m, name):
    return next(x for x in m["offers"] if x["name"] == name)


def mult(m, names, k):
    for n in names: o(m, n)["impulse"] *= k


# ---- the levers: (name, owner of the visual part, low fn, high fn) ----
def need_moments(k):  # TOO HEAVY -> PUMPED/2X EXP, gym unlock -> VIP, near goal -> AUTO+2X: right offer at the right moment
    return lambda m: mult(m, ("PUMPED 39", "2x EXP 249", "VIP 299", "AutoRep+2xEXP 349"), k)


def ladder(k):  # each owned pass shows the next step; owners see the rest more
    return lambda m: m.__setitem__("after_first", k)


def bundle2(price):  # VIP + 2X COINS (real sum 448)
    def f(m):
        m["offers"].append({"name": "VIP+2xCoins", "kind": "once", "price": price, "value": 1.9, "impulse": 0.15, "d0_reach": 0.2,
                            "blocked_by": ("VIP 299",), "grants": ("VIP 299",)})
    return f


def decoy(big_share):  # a big coin pack next to the middle one: the middle one looks smart, some buy the big one
    def f(m):
        c = o(m, "Coins packs")
        c["price"] = c["price"] * (1 + big_share)  # average basket grows
        c["value"] *= 1 + big_share * 0.8
    return f


def shelf(k):  # collection shelf: owned lit, missing dark
    return ladder(k)


def loss_frame(k):  # "your 2x ends in 5 min: keep it?" on REAL expiring boosts
    return lambda m: mult(m, ("Endless Stamina / Refill", "DNA / supplements / Titan"), k)


def social(k):  # "1,204 lifters own VIP" from real counts
    def f(m):
        m["payer_potential"] *= k
    return f


def gifting(imp):  # buy a pass for a friend in the server (only pass owners do this)
    def f(m):
        m["offers"].append({"name": "Gift a pass", "kind": "repeat", "price": 249, "value": 0.55, "impulse": imp, "d0_reach": 0.0,
                            "needs": PASSES})
    return f


def daily(imp):  # a real daily deal (2 items, new each UTC day)
    def f(m):
        m["offers"].append({"name": "Daily deal", "kind": "repeat", "price": 199, "value": 0.9, "impulse": imp, "d0_reach": 0.0, "from_day": 1})
    return f


def limited_world(k):  # the North Star stand in the world + seen on other players
    return lambda m: mult(m, ("North Star 799",), k)


LEVERS = [
    ("need-moment offers", "logic", need_moments(1.25), need_moments(1.6)),
    ("pass ladder next step", "both", ladder(1.2), ladder(1.6)),
    ("bundle 2: VIP + 2X COINS 329", "both", bundle2(349), bundle2(329)),
    ("decoy big coin pack", "both", decoy(0.15), decoy(0.35)),
    ("collection shelf", "visual", shelf(1.1), shelf(1.3)),
    ("loss framing on expiring boosts", "logic", loss_frame(1.15), loss_frame(1.4)),
    ("social proof real counts", "both", social(1.02), social(1.08)),
    ("gifting", "both", gifting(0.02), gifting(0.06)),
    ("daily rotating deal", "both", daily(0.06), daily(0.15)),
    ("North Star in the world", "visual", limited_world(1.5), limited_world(3.0)),
]

if __name__ == "__main__":
    q = S.q
    for peak in (False, True):
        base = run(lambda m: None, peak)
        be = q([r["earned"] for r in base], .5)
        bc = q([r["conv"] for r in base], .5)
        print(f"\n=== {'AD PEAK (new x5, 21 days)' if peak else 'TODAY (1,469 DAU)'}: base earned p50 {be:,.0f} R$ / 30 days, conv {bc:.2%} ===")
        rows = []
        for name, owner, lo, hi in LEVERS:
            l = q([r["earned"] for r in run(lo, peak)], .5) / be - 1
            h = q([r["earned"] for r in run(hi, peak)], .5) / be - 1
            rows.append(((l + h) / 2, name, owner, l, h))
        for mid, name, owner, l, h in sorted(rows, reverse=True):
            print(f"  {name:36} {owner:7} low {l:+6.1%}  high {h:+6.1%}  mid {mid:+6.1%}")
        allin = run(lambda m: [x[3](m) for x in LEVERS], peak)
        a = q([r["earned"] for r in allin], .5)
        ac = q([r["conv"] for r in allin], .5)
        print(f"  ALL levers (high guesses): earned {a:,.0f} R$ ({a/be-1:+.0%}), conv {ac:.2%}")
        allo = run(lambda m: [x[2](m) for x in LEVERS], peak)
        a = q([r["earned"] for r in allo], .5)
        print(f"  ALL levers (low guesses):  earned {a:,.0f} R$ ({a/be-1:+.0%})")
