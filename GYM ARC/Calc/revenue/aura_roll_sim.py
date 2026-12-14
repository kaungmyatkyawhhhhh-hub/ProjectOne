# 14 Dec 2026, aura-roll: price the Aura Roll's Robux offers on the replan base model (replan_base.json).
# Offers: AURA ROLLS x3 / x10 (product_repeat), LUCKY AURAS pass (x2 Legendary+Mythic luck).
# Aura Pack (199, 5 exclusive auras) was never in the base model; added as-is to see the overlap.
import json, subprocess, sys, os
here = os.path.dirname(os.path.abspath(__file__))
base = json.load(open(os.path.join(here, "replan_base.json")))
OFFERS = [
    {"name": "Aura Rolls x3", "kind": "product_repeat", "price": 49, "value": 0.7, "impulse": 0.05, "seen_from_day": 0},
    {"name": "Aura Rolls x10", "kind": "product_repeat", "price": 149, "value": 0.8, "impulse": 0.025, "seen_from_day": 1},
    {"name": "Lucky Auras pass", "kind": "pass", "price": 199, "value": 1.2, "impulse": 0.03, "seen_from_day": 0},
]
def run(model, *extra):
    p = os.path.join(here, "_aura_tmp.json"); json.dump(model, open(p, "w"))
    out = subprocess.run([sys.executable, os.path.join(here, "revenue_sim.py"), p, *extra], capture_output=True, text=True).stdout
    return out
withA = dict(base); withA["offers"] = base["offers"] + OFFERS
print("== BASE (replan)"); print(run(base))
print("== WITH AURA ROLL OFFERS"); print(run(withA))
for o in OFFERS:
    print("== sweep", o["name"]); print(run(withA, "--sweep", o["name"]))
os.remove(os.path.join(here, "_aura_tmp.json"))
