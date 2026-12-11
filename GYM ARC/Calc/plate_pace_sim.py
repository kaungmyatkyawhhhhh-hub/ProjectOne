"""GYM ARC plate pacing sim (8 Dec 2026). Owner: "at start of the game u reach 1m easily and then at like late game, even
reaching from 1B to 2B is so hard and it keeps getting slower to increase plates, therefore people almost never use the
big plates."

Live formula (read from Studio v3257, Config/Gains, Muscles, Machines, PlateTiers):
  xp per rep  = 34 (Gains.BaseXp) x tier.gains x share x Total x genetics x quality x gym x alterBonus / (1 + level/50)
  muscle xp   = L^2 + 19 L ; shown EXP = xp x 98.04 (Muscles.ExpPerXp)   -> EXP ~ L^2, EXP/min ~ gains / L
  weight steps before the plates: gains +15% a step, ~+12 levels a step (Starter 1 -> Gem Mine top 153.9 at level 346)
  PLATE steps (8 tiers x 13): gains = the machine's TOP gains for every step (flat!), gate = the main muscle's current EXP,
  geometric from 12.4M (level 346) to the tier's gateExp: 250M, 700M, 1.9B, 5.3B, 14.5B, 40B, 110B, 300B (x2.75 a tier)
=> with flat gains, time from E to r*E grows like E^1.5: every tier ~x4.6 longer than the one before = the wall.

A late-game free player (assumptions, one muscle trained on its best machine in the Gem Mine):
  Total = 1 + spurt 3.3 (6'0" 4.3) + trainers 0.5 = 4.8 ; gym x2.5 (Gem Mine) ; alter 20 bonus 1 + 0.15 x 20 = 4.0 ;
  quality ~1.4 (PUMPED part time, BIG REP, POWER RING) ; 45 reps a minute ; genetics x1.
Absolute minutes depend on those; the SHAPE (ratio tier to tier) does not.
Run: python plate_pace_sim.py
"""
import math

EXP_PER_XP = 50000 / (15 * 15 + 19 * 15)
def shown(L): return (L * L + 19 * L) * EXP_PER_XP
def level_of(exp): x = exp / EXP_PER_XP; return (-19 + math.sqrt(361 + 4 * x)) / 2

TOP_GAINS, FROM_LEVEL, STEPS = 153.9, 346, 13
M = 4.8 * 2.5 * 4.0 * 1.4
# (9 Dec, rom hold 3) full-range reps take 1.15 s, not 1.05 s (MachineClient FEEL.Press 0.35 -> 0.45): fewer reps a minute,
# and Config/Gains.TempoScale (1.15 / 1.05) pays each rep that much more, so EXP a minute is the same as before
TEMPO = 1.15 / 1.05
REPS = 45 / TEMPO
NAMES = ["100", "120", "140", "160", "180", "200", "220", "240"]
GATES_NOW = [250e6, 700e6, 1.9e9, 5.3e9, 14.5e9, 40e9, 110e9, 300e9]

def steps(gates, G):
    """[(level gate, gains)] for every plate step, in order"""
    out, frm = [], shown(FROM_LEVEL)
    for k, to in enumerate(gates):
        for s in range(1, STEPS + 1):
            e = frm * (to / frm) ** (s / STEPS)
            out.append((math.ceil(level_of(e)), TOP_GAINS * G ** (k + s / STEPS)))
        frm = to
    return out

def run(gates, G, label):
    st = steps(gates, G)
    L, t, gains, i = float(FROM_LEVEL), 0.0, TOP_GAINS, 0
    rows, tier_t = [], 0.0
    targets = [math.ceil(level_of(g)) for g in gates]
    k = 0
    while k < len(gates):
        while i < len(st) and L >= st[i][0]:   # lift the heaviest unlocked step
            gains = st[i][1]; i += 1
        xp_rep = 34 * gains * M / (1 + L / 50) * TEMPO
        dL = 1.0
        reps = (2 * L + 20) / xp_rep
        t += reps / REPS; L += dL
        if L >= targets[k]:
            rate = xp_rep * EXP_PER_XP * REPS
            rows.append((NAMES[k], gates[k], t - tier_t, t, rate, gains))
            tier_t = t; k += 1
    print(f"\n#### {label}")
    print("plate | gate EXP | min for this tier | total min | EXP/min there | EXP/rep gains x")
    for n, g, dt, tt, rate, gn in rows:
        print(f"{n:>5} | {g:9.3g} | {dt:8.1f} | {tt:8.1f} | {rate:10.3g} | {gn / TOP_GAINS:6.1f}")
    return rows

if __name__ == "__main__":
    print(f"start: level {FROM_LEVEL} = {shown(FROM_LEVEL):.3g} EXP a muscle (Gem Mine top), multiplier {M:.0f}, {REPS:.1f} reps/min (x{TEMPO:.3f} EXP a rep)")
    before = run(GATES_NOW, 1.0, "BEFORE (live): gates x2.75 a tier, plate gains flat")
    GATES_NEW = [250e6, 500e6, 1e9, 2e9, 4e9, 8e9, 16e9, 32e9]
    after = run(GATES_NEW, 1.9, "AFTER: gates x2 a tier (250M, 500M, 1B, 2B ... 32B), plate gains x1.9 a tier")
    print("\nside by side (minutes for each tier):")
    for b, a in zip(before, after):
        print(f"{b[0]:>5} LB  before {b[2]:8.1f}  after {a[2]:6.1f}")
