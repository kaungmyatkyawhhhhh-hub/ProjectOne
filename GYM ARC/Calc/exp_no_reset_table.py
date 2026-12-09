"""EXP never drops (10 Dec, owner idea): the shown EXP = a bank of what each reset took + today's EXP. Goal table.
Shown HUD EXP = 18 muscles x (L^2 + 19 L) / RepUnitXp (small unit, RepUnitXp = 34 x 0.75 / 1.05). Growth Spurts reset to 0
(bank += all of it); alters keep 25% (bank += 75%). Run: python exp_no_reset_table.py"""
UNIT = 34 * 0.75 / 1.05
def total(L): return 18 * (L * L + 19 * L) / UNIT
def f(x):
    for s, d in (("B", 1e9), ("M", 1e6), ("K", 1e3)):
        if x >= d: return "%.3g%s" % (x / d, s)
    return "%d" % x
GS = [9, 20, 31, 34, 41, 47]
AL = [100, 320, 380, 426, 449, 473, 509, 534, 547, 565, 581, 612, 632, 767, 880, 1266, 1344, 1395, 1441, 1487]
bank = 0.0
print("stage | goal level | goal TODAY (resets) | goal NEW (never drops) | bank after")
for i, L in enumerate(GS):
    print("GS%-3d | %5d | %10s | %10s | %s" % (i + 1, L, f(total(L)), f(bank + total(L)), f(bank + total(L))))
    bank += total(L)
start = 0.0
for i, L in enumerate(AL):
    goal = total(L)
    print("A%-4d | %5d | %10s | %10s | %s" % (i + 1, L, f(goal), f(bank + goal), f(bank + 0.75 * goal)))
    bank += 0.75 * goal
