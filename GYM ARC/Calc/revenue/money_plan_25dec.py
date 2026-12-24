"""25 Dec 2026: which shop earns most? Fits each item's sales to the 28 days up to 3 Dec (the last month with a
working first Growth Spurt), then changes only the shop. Uses revenue_sim v2. Compare the RATIOS, not the totals."""
import sys, json, copy, time
sys.path.insert(0, "C:/Users/kaung/.claude/skills/robux-revenue-sim/scripts")
import revenue_sim as R
# name, kind, price, value, sales in 28 days (real, vault 4 Dec snapshot)
REAL = [("VIP","pass",299,1.5,38),("Auto Rep","pass",249,1.8,47),("2x EXP","pass",249,1.4,21),("Premium Pack","product_once",199,1.5,23),
 ("Medium Coins","product_repeat",99,1,8),("Large Coins","product_repeat",249,1,13),("Extra Trainer","pass",99,1.3,32),("Extra Trainer 2","pass",149,1.3,14),
 ("Titan Serum x3","product_repeat",399,1,8),("Endless Stamina","product_repeat",49,1,55),("DNA x3","product_repeat",249,1,10),
 ("Skins","product_repeat",299,1,16),("Starter Pack","product_once",29,2,55),("Monster Mix","product_repeat",93,1,16),("VIP deal","pass",209,1.5,6),
 ("2x Coins","pass",149,1.2,8),("Aura Pack","pass",199,1.2,5)]
DAU, NEW = 3014, 2600
def base(wtp, budget):
    m = dict(copy.deepcopy(R.EXAMPLE), days=28, new_players_per_day=NEW*6, retention={"d1":.071,"d7":.0136,"d30":.0024}, minutes_per_day_active=9,
             payer_potential=.011, wtp_median=wtp, wtp_sigma=1.2, budget_x=budget, calibrated=True, runs=1, active_spender_share=0)
    m["offers"] = [dict(name=n,kind=k,price=p,value=v,impulse=.03,seen_from_day=0) for n,k,p,v,_ in REAL]
    return m
def spend(m, n=3, s0=11):
    out = {}
    for i in range(n):
        for k, v in R.simulate(m, s0+i, exact=True)["by_offer"].items(): out[k] = out.get(k,0)+v/n/6
    return out
def fit(m):
    want = {n: s for n,_,_,_,s in REAL}
    for _ in range(7):
        got = spend(m, 2)
        for o in m["offers"]:
            o["impulse"] = min(.9, o["impulse"]*max(.2,min(5, want[o["name"]]/max(.3, got[o["name"]]/o["price"])))**.9)
    return m
def shop(m, drop=(), price={}, add=()):
    m = copy.deepcopy(m)
    m["offers"] = [o for o in m["offers"] if o["name"] not in drop]
    for o in m["offers"]: o["price"] = price.get(o["name"], o["price"])
    m["offers"] += [dict(o) for o in add]
    return m
RET = ["Extra Trainer","Extra Trainer 2","Titan Serum x3","Endless Stamina","Monster Mix","VIP deal","Aura Pack"]
CUT = {"Medium Coins":49,"Large Coins":129,"Starter Pack":79,"Premium Pack":249}
MID = {"Medium Coins":79,"Large Coins":199,"Starter Pack":79,"Premium Pack":249}
KEEP = {"Starter Pack":79,"Premium Pack":249}
if __name__ == "__main__":
    t = time.time(); rows = {}
    for wtp in (150, 400):
        for budget in (2, None):
            m = fit(base(wtp, budget)); imp = {o["name"]:o["impulse"] for o in m["offers"]}
            new = lambda n,k,p,v,i: dict(name=n,kind=k,price=p,value=v,impulse=i,seen_from_day=0)
            limited = [new("Limited aura","product_once",799,1.6,.02), new("Limited pack","product_once",1299,1.8,.012)]
            back = [r for r in RET if r not in ("Extra Trainer","Extra Trainer 2","Endless Stamina")]
            S = {"old shop": m, "planned build": shop(m, RET, CUT), "planned, coins 79/199": shop(m, RET, MID), "planned, coins kept": shop(m, RET, KEEP),
                 "keep sellers, coins kept": shop(m, back, KEEP), "keep sellers, coins 79/199": shop(m, back, MID),
                 "keep sellers + one limited": shop(m, back, KEEP, limited)}
            tot = {k: sum(spend(x, 4, 77).values())*.7 for k,x in S.items()}
            for k,v in tot.items(): rows.setdefault(k,[]).append((round(v), v/tot["old shop"]-1))
    print("columns: wtp150 tight budget | wtp150 no budget | wtp400 tight | wtp400 none   (real month: 48,082)")
    for k, r in rows.items(): print(f"{k:30}", "  ".join(f"{v:>7,} {d:+.0%}" for v,d in r))
    print("seconds", round(time.time()-t))
