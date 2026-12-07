"""Grinder top-end proposal v2 (7 Dec 2026, owner: NO titles at all): lifetime 'canes lifted' track (aura stages + EXP),
one Saturday grinder item, a 12k Blender showpiece (Climb step 4). Same earning model as cane_economy_check.py.
Usage: python grinder_topend_sim.py"""
import importlib.util
spec = importlib.util.spec_from_file_location("c", "cane_economy_check.py"); c = importlib.util.module_from_spec(spec); spec.loader.exec_module(c)
BASE = [("Santa Hat", 40, 0), ("Gingerbread", 200, 0), ("Frost Titan", 750, 0), ("Frost Scarf", 400, 0),
        ("Candy Cane Aura", 800, 12), ("Blizzard Aura", 1500, 0), ("Blizzard Crown", 5000, 0)]
TRACK = [("Legend I", 5000), ("Legend II", 10000), ("Legend III", 20000)]
VARIANTS = {
    "A: Sat19 2,500 + Showpiece 12,000": BASE + [("Sat 19 Dec item", 2500, 19), ("Sat 2 Jan item", 300, 33), ("SHOWPIECE", 12000, 0)],
    "B: Sat19 2,500 + Showpiece 10,000": BASE + [("Sat 19 Dec item", 2500, 19), ("Sat 2 Jan item", 300, 33), ("SHOWPIECE", 10000, 0)],
}
def sim(kind, rpm, ladder):
    canes, earned, claimed, bought, got = 0.0, 0.0, 0, set(), {}
    for day in range(c.START, c.END + 1):
        if not c.plays(kind, day): continue
        inc = c.session(c.MINUTES[kind], rpm)
        for d in range(claimed + 1, min(day, 24) + 1): inc += c.CAL[d - 1]
        claimed = max(claimed, min(day, 24)); canes += inc; earned += inc
        for n, goal in TRACK:
            if n not in got and earned >= goal: got[n] = day
        for n, p, o in ladder:          # buy in order; an item not open yet is skipped, an unaffordable one waits
            if n in bought or day < o: continue
            if canes >= p: canes -= p; bought.add(n); got[n] = day
            else: break
    return got, canes, earned
for name, ladder in VARIANTS.items():
    print(f"\n#### {name}")
    for rpm in (42, 30):
        for kind in ("casual", "regular", "grinder"):
            got, left, earned = sim(kind, rpm, ladder)
            keep = ("Blizzard Crown", "Sat", "SHOWPIECE", "Legend")
            print(f"{rpm} {kind:8} lifted {earned:6.0f} | " + " | ".join(f"{n} {c.date(d)}" for n, d in sorted(got.items(), key=lambda x: x[1]) if n.startswith(keep)) + f" | spare {left:.0f}")
