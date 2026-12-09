"""Endless LEGEND stars (10 Dec 2026, founder brief, design only). Owner: "it must not be ez. what is the requirements?"
Driver: STAR POINTS = EXP you lift on machines AFTER becoming a Legend, counted WITHOUT your star bonus (so stars can't
snowball stars), in the small shown unit (Muscles.Small), split into 6 equal group parts (Chest / Back / Arms /
Shoulders / Core / Legs): a group's part only fills from that group's reps, so one cheap machine can't do it.
Pace base = the calibrated number_curve_sim at Alter 15 (all muscles ~L880, plates owned on the 9 Dec alter ladder,
best step 329.9 gains, Growth Spurt bonus 4.3 + trainers 0.3, quality 1.35, Gem Mine x2.5, alter x3.25,
diminish 1/(1+L/50)). Assumption: the raw pace stays ~flat after Alter 15 (more plates / alters 16-25 up, diminish down).
Run: python endless_stars_sim.py
"""
import math
import number_curve_sim as S

F = S.calibrate()
L = 880
xp_rep = 34 * S.TEMPO * 329.9 * (1 + (4.3 - 1) + 0.3) * S.Q * 2.5 * S.alter_bonus(15) / (1 + L / 50)
REP_UNIT = 34 * S.TEMPO          # Muscles.RepUnitXp (same tempo as the sim) -> small unit
per_muscle_hour = xp_rep * F * S.REPS_MIN * 60 / REP_UNIT
R0 = per_muscle_hour * S.N_MUSCLES    # raw star points an hour, all 18 muscles (free, no star bonus)

# hours of NORMAL play (free player, Alter-15 pace) from star N-1 to star N
A, P = 0.17, 1.05
def hours(n): return A * n ** P
def need(n): return hours(n) * R0         # star points for star n

TOP = 2.0 * 1.15 * 1.2   # 2x EXP pass, Pumped +15% forever, boosts ~1.2 part time (top player, counts: not a star bonus)
FREE_DAY, TOP_DAY = 1.5, 4.0  # hours played a day
def legend_bonus_new(n):  # proposed: +0.10 a star to 20, then +0.05
    return 0 if n == 0 else 1.0 + 0.10 * (min(n, 20) - 1) + 0.05 * max(0, n - 20)
def legend_bonus_now(n): return 0 if n == 0 else 1.0 + 0.10 * (n - 1)
def v1(n): return 3.5 + 0.15 * (n - 10) if n >= 10 else None  # old reset-era floor

print("Alter-15 pace: %.0f small EXP an hour per muscle, %.0f star points an hour (18 muscles, free)" % (per_muscle_hour, R0))
print("star | points for this star | cum points | free h this star | free cum h | free days | top h this star | top cum days | bonus now -> new")
cum, cumh = 0, 0
rows = {}
for n in range(12, 151):
    cum += need(n); cumh += hours(n)
    rows[n] = (need(n), cum, hours(n), cumh)
for n in (12, 15, 20, 30, 50, 75, 100, 101, 150):
    p, c, h, ch = rows[n]
    print("%4d | %12s | %12s | %6.1f | %7.0f | %6.0f | %6.1f | %6.0f | x%.1f -> x%.1f" % (
        n, S.fmt(p), S.fmt(c), h, ch, ch / FREE_DAY, h / TOP, ch / TOP / TOP_DAY, 1 + legend_bonus_now(n), 1 + legend_bonus_new(n)))
print("old reset saves keep their floor: ★100 x%.1f, ★150 x%.1f (PerksV1)" % (1 + v1(100), 1 + v1(150)))
print("★101 for a ★100 top player: %.1f h of play (%.1f days at %d h/day); free: %.0f h" % (hours(101) / TOP, hours(101) / TOP / TOP_DAY, TOP_DAY, hours(101)))

# ---- v2 (10 Dec, owner: "if the 100 star player gets 1 star slower than the 1 star player, they will lose motivation") ----
# TIME per star flat: points count WITH your star bonus; star N+1 needs BASE x your star multiplier (1 + ExpOf), so the bonus
# cancels exactly (no snowball). Plates / alters / passes are NOT in the requirement: getting stronger or paying = faster.
HOURS = 2.5
BASE = HOURS * R0
PAY_2X, TOP2 = 2.0, 2.0 * 1.15 * 1.2
print("\nv2 flat time: BASE = %.2fM star points (%.1f h of Alter-15 free pace) x your star multiplier" % (BASE / 1e6, HOURS))
print("star | your star mult (new) | requirement | free h | 2x pass h | top h (2x+Pumped+boosts) | free total from ★11 | top total")
for n in (12, 15, 20, 30, 50, 75, 100, 101, 150):
    m = 1 + legend_bonus_new(n - 1)
    print("%4d | x%.2f | %7s | %.1f | %.2f | %.2f | %4.0f h | %4.0f h" % (n, m, S.fmt(BASE * m), HOURS, HOURS / PAY_2X, HOURS / TOP2, (n - 11) * HOURS, (n - 11) * HOURS / TOP2))
m_old = 1 + v1(100)
print("old ★100 save (floor x%.1f): ★101 needs %s, still %.1f h free / %.2f h top" % (m_old, S.fmt(BASE * m_old), HOURS, HOURS / TOP2))

# ---- v3 BUILD (10 Dec, owner: old system gave a top player ~4.5 min a star; founder: ~10 min free, ~5 min top) ----
# Live best plate step at L880 on the x1.07 ladder = 153.9 x 1.07^8 = 264.4 (the v1/v2 rows above used the x1.10 329.9).
G880 = 153.9 * 1.07 ** 8
R_live = R0 * G880 / 329.9
MIN = 10
BASE3 = R_live * MIN / 60
print("\nv3: live Alter-15 pace %.0f star points an hour -> base %.0f points a star (%d min free)" % (R_live, BASE3, MIN))
print("Pace P0 (gains x alter / (1 + L/50)) = %.2f" % (G880 * 3.25 / (1 + 880 / 50)))
for label, mult in (("free", 1), ("2x pass", 2.0), ("top 2x+Pumped+boosts", TOP2)):
    print("  %-22s %.1f min a star at any star count" % (label, MIN / mult))
for n in (12, 20, 50, 101, 150, 200):
    print("  ★%d bonus x%.2f" % (n, 1 + (1.0 + 0.10 * (min(n, 20) - 1) + 0.01 * max(0, n - 20))))
