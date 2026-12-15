"""Recovery Supplement + Shake Bundle rework (15 Dec 2026, money-system part 11). Same model as store_consolidate_sim.py
(attention 8 offers a day). Three cases for the two stamina items (value = how much a would-be payer thinks they're worth):
  v4072: before the 3 s refill off the machine; 3s-refill: refill makes them near useless; rework: in-set perks
  (Recovery: reps cost 35% less for 30 min; Shake: free reps + 50% EXP for 30 s). Values are judgement, not data."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import store_consolidate_sim as S
CASES = {"v4072 (old refill)": {"Recovery Supp x1": .55, "Recovery Supp x5": .6, "Shake Bundle": .6},
         "3 s refill, no rework": {"Recovery Supp x1": .3, "Recovery Supp x5": .33, "Shake Bundle": .35},
         "rework (in-set perks)": {"Recovery Supp x1": .62, "Recovery Supp x5": .66, "Shake Bundle": .66}}
for name, vals in CASES.items():
    offers = [dict(o, value=vals.get(o["name"], o["value"])) for o in S.AFTER]
    p10, p50, p90, usd, pr, by = S.run(offers, 8)
    two = sum(by[k] for k in vals)
    print(f"{name:24} total p50 {p50:,.0f} R$ (p10 {p10:,.0f}, p90 {p90:,.0f}) | the 2 items {two:,.0f} R$ | " + ", ".join(f"{k} {by[k]:,.0f}" for k in vals))
