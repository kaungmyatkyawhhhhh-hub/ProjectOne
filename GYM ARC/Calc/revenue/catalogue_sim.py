"""7 Dec: catalogue fixes on the high-ARPPU calibration (pp 0.0045, wtp 700). Hidden items get a low impulse today
(Pump Shop / Inventory only); 'in the Store' raises it. Cutting weak SKUs = a small lift to the others' impulse (less choice)."""
import copy, sys
sys.argv = ["x"]
import payer_conv_sim as S
S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0, "runs": 80})
hidden = [
    {"name": "Alter skins 199", "kind": "once", "price": 199, "value": 1.0, "impulse": 0.04, "d0_reach": 0.0},
    {"name": "Bundles 45/179/549", "kind": "repeat", "price": 179, "value": 0.9, "impulse": 0.03, "d0_reach": 0.0},
    {"name": "Titan Serum 149", "kind": "repeat", "price": 149, "value": 0.7, "impulse": 0.03, "d0_reach": 0.0},
]
S.BASE["offers"] += hidden
def q(v,p): return S.q(v,p)
def run(label, fn=None):
    m = copy.deepcopy(S.BASE)
    if fn: fn(m)
    rs = S.run(m)
    e=[r["earned"] for r in rs]; c=[r["conv"] for r in rs]
    return label, q(e,.5), q(e,.1), q(e,.9), q(c,.5)
def off(m,n): return S.offer(m,n)
rows=[run("BASE (+hidden items as today)")]
def store_skins(m): off(m,"Alter skins 199")["impulse"]=0.2
def store_bundles(m): off(m,"Bundles 45/179/549")["impulse"]=0.15; off(m,"Titan Serum 149")["impulse"]=0.12
def cut_weak(m):
    for o in m["offers"]:
        if o["name"] in ("Auto Rep 249","VIP 299","2x EXP 249","Extra Trainer 99/149"): o["impulse"]*=1.08
def tempting(m):  # benefit lines + art + AUTO REP button: passes feel worth more, seen more
    for n in ("Auto Rep 249","VIP 299","2x EXP 249","Extra Trainer 99/149","Skins + Aura Pack"):
        off(m,n)["value"]*=1.1; off(m,n)["impulse"]*=1.15
def trainer_need(m): off(m,"Extra Trainer 99/149")["impulse"]*=1.6
rows.append(run("1 Alter skins in the Store", store_skins))
rows.append(run("2 Bundles + Titan in the Store", store_bundles))
rows.append(run("3 Cut weak SKUs from the grid", cut_weak))
rows.append(run("4 Tempting passes (benefit lines, art, AUTO REP btn)", tempting))
rows.append(run("5 Extra Trainer at slots-full moment", trainer_need))
rows.append(run("ALL 1-5", lambda m:(store_skins(m),store_bundles(m),cut_weak(m),tempting(m),trainer_need(m))))
b=rows[0][1]; bc=rows[0][4]
for l,e,lo,hi,c in rows: print(f"{l:55} earned p50 {e:8,.0f} (p10 {lo:7,.0f}-p90 {hi:7,.0f}) {e/b-1:+.0%}  conv {c:.2%} x{c/bc:.2f}")
