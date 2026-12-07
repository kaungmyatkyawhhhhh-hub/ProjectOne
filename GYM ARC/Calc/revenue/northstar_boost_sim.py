"""GYM ARC: NORTH STAR boosts (7 Dec 2026, worker north-star).
Owner: "boosts are gonna be crazy too" -> the limited gets power: x2 COINS (multiplies, like the 2x Coins pass),
+100% EXP (ADDS like every other boost: Config/Gains.Total), STARLIGHT (+10% EXP for you and everyone within 30 studs).
Two questions:
 1. Revenue: does real power raise sales (Gym League's limiteds are power packs: 2.76x muscle / 3.36x cash)?
    Reuses ads_sim (high-ARPPU calibration, 1,469 DAU, 500 stock). Appeal `value` is a guess: look-only 1.4 / +15%
    scarcity lift (the old case) vs boosts 2.0 / +30%. Cannibalisation: each North Star buyer is assumed to skip a 2x
    Coins pass (149) half the time (x2 coins overlaps it), subtracted from the total.
 2. Balance: what the boost does to EXP speed at each stage (the real Config numbers), alone and with every pass.
Usage: python northstar_boost_sim.py
"""
import contextlib, copy, io, random, sys
sys.argv = ["x"]
with contextlib.redirect_stdout(io.StringIO()):
    import ads_sim as A
S = A.S
q = S.q

LOOK = dict(A.LIM, value=1.4, lift=0.15)
BOOST = dict(A.LIM, value=2.0, lift=0.30)
CANNIBAL = 149 * 0.5 * S.BASE["creator_share"]


def run(lim, ads, days_burst=7, runs=40):
    m = copy.deepcopy(S.BASE); m["runs"] = runs
    rng = random.Random(9)
    return [A.simulate(m, rng, ads, lim, [copy.deepcopy(A.PUMPED), copy.deepcopy(A.BUNDLE)], days_burst) for _ in range(runs)]


print("== 1. Revenue, 30 days (PUMPED + bundle live). Sold of 500, creator R$ p50 ==")
print(f"{'case':44} {'look-only sold':>16} {'R$ p50':>9} {'boosts sold':>14} {'R$ p50':>9} {'- cannibal':>11} {'diff':>7}")
for label, ads, burst in [("no ads (today)", 0, 7), ("300 USD ads, 3,000 plays", 3000, 7),
                          ("300 USD ads, 10,000 plays", 10000, 7),
                          ("peak like before (x5 players 21 d)", S.BASE["new_players_per_day"] * 4 * 21, 21)]:
    a = run(LOOK, ads, burst, 20 if burst == 21 else 40)
    b = run(BOOST, ads, burst, 20 if burst == 21 else 40)
    sa, sb = [r["sold"] for r in a], [r["sold"] for r in b]
    ea, eb = q([r["earned"] for r in a], .5), q([r["earned"] for r in b], .5)
    ebc = eb - q(sb, .5) * CANNIBAL
    print(f"{label:44} {q(sa,.1):>4}-{q(sa,.5):>3}-{q(sa,.9):>3}     {ea:>9,.0f} {q(sb,.1):>4}-{q(sb,.5):>3}-{q(sb,.9):>3}   {eb:>9,.0f} {ebc:>11,.0f} {ebc/ea-1:>+7.0%}")

print("\n== 2. Balance: EXP multiplier of the shared part (Gains.Total x 2x pass), real Config numbers ==")
# Growth Spurt bonus (Config/GrowthSpurts.Stages): 0 -> 1, GS1 1.36, GS3 2.07, 6'0" 4.3; alters multiply outside (same for all)
stages = [("new player (GS0)", 1.0), ("Growth Spurt 1", 1.36), ("Growth Spurt 3", 2.07), ("6'0\" (GS6)", 4.3)]
def total(spurt, adds, mult):  # Gains.Total: 1 + sum of extras; the 2x EXP pass multiplies
    return (spurt + sum(adds)) * mult
print(f"{'stage':20} {'free':>6} {'NS only':>8} {'NS gain':>8} {'all passes':>11} {'+NS':>7} {'NS gain':>8} {'NS+Starlight':>13}")
for name, sp in stages:
    free = total(sp, [], 1)
    ns = total(sp, [1.0, 0.10], 1)  # +100% EXP + its own Starlight
    allp = total(sp, [0.10, 0.15], 2)  # VIP +10%, PUMPED +15%, 2x EXP pass
    allns = total(sp, [0.10, 0.15, 1.0, 0.10], 2)
    near = total(sp, [0.10], 1)  # a FREE player standing near an owner
    print(f"{name:20} {free:>6.2f} {ns:>8.2f} {ns/free:>7.2f}x {allp:>11.2f} {allns:>7.2f} {allns/allp:>7.2f}x   free near: {near/free:.2f}x")

print("\nCoins: x2 multiplies after the cap (BoostService coinBoost), like the 2x Coins pass:")
for name, adds, mult in [("free", [], 1), ("North Star", [], 2), ("VIP + 2x Coins", [0.25], 2), ("VIP + 2x Coins + North Star", [0.25], 4)]:
    print(f"  {name:30} x{(1 + sum(adds)) * mult:.2f}")

# ---------------------------------------------------------------------------------------------------------------------
# 3. (7 Dec, founder + owner: "our stats rn is just 3 ... people wont buy it") the FULL North Star perk set: every line a
# real server key (Config/Auras.Perks). How the new keys stack with +100% EXP for PROGRESS speed (Growth Spurts):
#   autoRep +a   Auto Rep reps come (1+a)x faster (BoostService repSpeed): EXP/hour x(1+a) for auto-reppers only
#   progress +p  spurt goals need EXP/(1+p) (GrowthSpurts.BoostedLevel): spurt speed x(1+p)
#   maxStamina   bigger tank = fewer rests; modelled as active share s0 -> s0*(1+m)/(1+s0*m) (rest time unchanged per tank)
#   boostTime / offline / showPrize: coins and convenience, no EXP rate
print("\n== 3. FULL perk set: spurt-progress speed vs a free player (same stage, same passes) ==")
SETS = {
    "founder start": dict(exp=1.0, autoRep=0.35, progress=0.15, maxStamina=0.50),
    "trimmed":       dict(exp=1.0, autoRep=0.25, progress=0.10, maxStamina=0.50),
    "8 Dec PACK: aura alone": dict(exp=1.0, autoRep=0.0, progress=0.15, maxStamina=0.0),
    "8 Dec PACK: aura + gauntlets": dict(exp=1.0, autoRep=0.35, progress=0.15, maxStamina=0.50),
}
S0 = 0.70  # assumed active share of a session when stamina gates (30% resting)
def active(m): return S0 * (1 + m) / (1 + S0 * m)
for label, P in SETS.items():
    print(f"-- {label}: " + ", ".join(f"{k} +{v:.0%}" for k, v in P.items()))
    print(f"{'stage':20} {'tapper':>8} {'auto-rep':>9} {'all passes+auto':>16}")
    for name, sp in stages:
        base_t = total(sp, [], 1) * S0
        ns_t = total(sp, [P['exp'], 0.10], 1) * active(P['maxStamina']) * (1 + P['progress'])
        ns_a = ns_t * (1 + P['autoRep'])
        allp = total(sp, [0.10, 0.15], 2) * S0
        alln = total(sp, [0.10, 0.15, P['exp'], 0.10], 2) * active(P['maxStamina']) * (1 + P['progress']) * (1 + P['autoRep'])
        print(f"{name:20} {ns_t/base_t:>7.2f}x {ns_a/base_t:>8.2f}x {alln/allp:>15.2f}x")
print("Gym League's 2,199 R$ pack for reference: Muscle Growth x1.64 * x2.76 = x4.5 on one stat (2 items).")
