import json, copy, sys, importlib.util
S="C:/Users/kaung/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/rpm/27cf2542/d2e9f6d2/plugin_015VAYFLJrL7Su3e9QdQtd6m/skills/robux-revenue-sim/scripts/revenue_sim.py"
spec=importlib.util.spec_from_file_location("rs",S); rs=importlib.util.module_from_spec(spec); spec.loader.exec_module(rs)
base=json.load(open("D:/ObsidianOne/Claude+Obsidian/GYM ARC/Calc/revenue/gymarc_real_calibrated.json",encoding="utf-8"))
def off(m,name): return next(o for o in m["offers"] if o["name"]==name)
def add(m,o): m["offers"].append(o)
def scale_imp(name,f):
    def g(m): off(m,name)["impulse"]*=f
    return g
W=[]
def w(label,fn): W.append((label,fn))
w("BASE", lambda m: None)
w("Holiday Pass 399 (x2 canes + title + gold tiles)", lambda m: add(m,{"name":"Holiday Pass","kind":"pass","price":399,"value":1.2,"impulse":0.045,"seen_from_day":0}))
w("Holiday Pass 199", lambda m: add(m,{"name":"Holiday Pass","kind":"pass","price":199,"value":1.2,"impulse":0.045,"seen_from_day":0}))
w("Advent Restore 25 (missed day)", lambda m: add(m,{"name":"Advent Restore","kind":"product_repeat","price":25,"value":1.5,"impulse":0.03,"seen_from_day":2}))
w("Bundles+Titan in the STORE (bundles x2 looks)", scale_imp("Big bundles (179-549)",2.0))
w("Whale pack 999 (new product)", lambda m: add(m,{"name":"Mega 999","kind":"product_repeat","price":999,"value":1.0,"impulse":0.012,"seen_from_day":3}))
w("Whale pack 1,999 (new product)", lambda m: add(m,{"name":"Mega 1999","kind":"product_repeat","price":1999,"value":1.0,"impulse":0.008,"seen_from_day":7}))
w("Pass bundle 'All the Gains' 599 (Auto Rep+2x EXP+VIP perks)", lambda m: add(m,{"name":"Pass bundle 599","kind":"product_once","price":599,"value":1.6,"impulse":0.025,"seen_from_day":1}))
w("Server Boost 99 (whole server x2, name on board)", lambda m: add(m,{"name":"Server Boost","kind":"product_repeat","price":99,"value":0.8,"impulse":0.035,"seen_from_day":1}))
w("Gift a pass to a friend (249 avg)", lambda m: add(m,{"name":"Gift pass","kind":"product_repeat","price":249,"value":1.0,"impulse":0.01,"seen_from_day":1}))
w("Private servers 100/mo", lambda m: add(m,{"name":"Private server","kind":"subscription","price":100,"value":1.2,"impulse":0.01,"seen_from_day":1,"monthly_churn":0.5}))
w("Experience subscription 'Gym Club' ~500 R$-eq/mo", lambda m: add(m,{"name":"Gym Club sub","kind":"subscription","price":500,"value":1.5,"impulse":0.01,"seen_from_day":2,"monthly_churn":0.35}))
w("Trainer Roll x10 for Robux 99 (odds shown)", lambda m: add(m,{"name":"Roll x10","kind":"product_repeat","price":99,"value":0.9,"impulse":0.05,"seen_from_day":0}))
w("Auto Rep free trial (Auto Rep looks x1.5)", scale_imp("Auto Rep pass",1.5))
w("Titan cards after MAX OUT fail / LIFT-OFF (supps x1.4)", scale_imp("Supplements (25-149)",1.4))
w("Starter Pack 29->49", lambda m: off(m,"Starter Pack 29").__setitem__("price",49))
w("Starter Pack 29->49 + worth more (value 2.4)", lambda m: (off(m,"Starter Pack 29").__setitem__("price",49), off(m,"Starter Pack 29").__setitem__("value",2.4)))
w("2x Coins 149->199", lambda m: off(m,"2x Coins pass").__setitem__("price",199))
w("VIP 299->399 (+chest)", lambda m: (off(m,"VIP pass").__setitem__("price",399), off(m,"VIP pass").__setitem__("value",1.8)))
w("More would-be payers +25% (better first-buy flow)", lambda m: m.__setitem__("payer_potential",m["payer_potential"]*1.25))
w("Retention D1 9.5 / D7 2.0 (Christmas build)", lambda m: m["retention"].update(d1=0.095,d7=0.02))
w("Session 9 -> 12 min (Creator Rewards / premium minutes)", lambda m: m.__setitem__("minutes_per_day_active",12))
def top15(m):
    off(m,"Big bundles (179-549)")["impulse"]*=2.0
    off(m,"Auto Rep pass")["impulse"]*=1.5
    off(m,"Supplements (25-149)")["impulse"]*=1.4
    off(m,"2x EXP pass")["impulse"]*=1.3
    off(m,"VIP pass")["impulse"]*=1.2
    m["payer_potential"]*=1.15
w("TOP 15 code package (no new products)", top15)
def owner10(m):
    add(m,{"name":"Holiday Pass","kind":"pass","price":399,"value":1.2,"impulse":0.045,"seen_from_day":0})
    add(m,{"name":"Advent Restore","kind":"product_repeat","price":25,"value":1.5,"impulse":0.03,"seen_from_day":2})
    add(m,{"name":"Mega 999","kind":"product_repeat","price":999,"value":1.0,"impulse":0.012,"seen_from_day":3})
    add(m,{"name":"Server Boost","kind":"product_repeat","price":99,"value":0.8,"impulse":0.035,"seen_from_day":1})
    add(m,{"name":"Gift pass","kind":"product_repeat","price":249,"value":1.0,"impulse":0.01,"seen_from_day":1})
    add(m,{"name":"Pass bundle 599","kind":"product_once","price":599,"value":1.6,"impulse":0.025,"seen_from_day":1})
    add(m,{"name":"Private server","kind":"subscription","price":100,"value":1.2,"impulse":0.01,"seen_from_day":1,"monthly_churn":0.5})
    off(m,"Starter Pack 29")["price"]=49; off(m,"Starter Pack 29")["value"]=2.4
w("TOP 10 owner package", owner10)
w("TOP 15 + TOP 10", lambda m: (top15(m), owner10(m)))
w("TOP15+TOP10 + Christmas retention", lambda m: (top15(m), owner10(m), m["retention"].update(d1=0.095,d7=0.02)))
only=sys.argv[1:] 
for i,(label,fn) in enumerate(W):
    if only and str(i) not in only: continue
    m=copy.deepcopy(base); fn(m)
    r=rs.runs(m)
    e=[x["earned_robux"] for x in r]; p=[x["payer_rate"] for x in r]; a=[x["arppu"] for x in r]
    print(f"{i:2} {label:62} earned p50 {rs.pct(e,.5):>9,.0f} (p10 {rs.pct(e,.1):>9,.0f} - p90 {rs.pct(e,.9):>9,.0f})  payers {rs.pct(p,.5):.2%}  arppu {rs.pct(a,.5):,.0f}", flush=True)
