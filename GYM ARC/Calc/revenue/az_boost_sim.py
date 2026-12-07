# ABSOLUTE ZERO drop (19 Dec - 2 Jan) perk tuning, same model as northstar_boost_sim.py section 3.
# Every key is a real Config/Auras.Perks key. Aura perks only while worn (one aura at a time);
# the 2nd item's perks are on whenever owned (like the North Star Gauntlets), so they stack with ANY aura.
stages = [("new player (GS0)", 1.0), ("Growth Spurt 1", 1.36), ("Growth Spurt 3", 2.07), ("6'0\" (GS6)", 4.3)]
S0 = 0.70
def active(m): return S0 * (1 + m) / (1 + S0 * m)
def total(sp, adds, mult): return (sp + sum(adds)) * mult
def speed(P, sp, auto, passes):
    base = total(sp, [0.10, 0.15] if passes else [], 2 if passes else 1) * S0
    v = total(sp, ([0.10, 0.15] if passes else []) + [P.get('exp', 0), P.get('starlight', 0)], 2 if passes else 1)
    v *= active(P.get('maxStamina', 0)) * (1 + P.get('progress', 0)) * (1 + (P.get('autoRep', 0) if auto else 0))
    return v / base
def add(*ps):
    o = {}
    for p in ps:
        for k, v in p.items(): o[k] = o.get(k, 0) + v
    return o
NS   = dict(exp=1.0, progress=0.15, starlight=0.10)                 # North Star aura
NSG  = dict(maxStamina=0.50, autoRep=0.35)                           # North Star Gauntlets (+boostTime)
AZ   = dict(exp=0.80, progress=0.30, maxStamina=0.60, autoRep=0.25)  # ABSOLUTE ZERO aura (+boostTime 40%)
AZH  = dict()                                                        # ZERO HALO: coins/offline/show only (+progress below)
AZH2 = dict(progress=0.10)
WO   = dict(exp=0.25, maxStamina=0.20)                               # WHITEOUT mini aura (299)
SETS = [("North Star aura", NS), ("NS pack (aura+gauntlets)", add(NS, NSG)),
        ("ABSOLUTE ZERO aura", AZ), ("AZ pack (aura + halo +10% spurt)", add(AZ, AZH2)),
        ("AZ aura + NS gauntlets (collector)", add(AZ, NSG, AZH2)), ("NS aura + AZ halo (collector)", add(NS, AZH2, NSG)),
        ("WHITEOUT mini", WO)]
print("Spurt-progress speed vs a free player at the same stage (tapper | auto-rep | all passes + auto)")
for label, P in SETS:
    print(f"-- {label}: " + ", ".join(f"{k} +{v:.0%}" for k, v in P.items()))
    for name, sp in stages:
        print(f"   {name:20} {speed(P, sp, False, False):5.2f}x {speed(P, sp, True, False):6.2f}x {speed(P, sp, True, True):6.2f}x")
print("\nCoins (adds before the cap; NS x2 multiplies): free 1.00 | NS x2.00 | AZ halo +60% = 1.60 | NS + AZ halo = 3.20")
print("Gym League 2,199 R$ pack: x4.5 on one stat. Rule: the AZ pack stays at or under the NS pack early, wins late (progress).")
