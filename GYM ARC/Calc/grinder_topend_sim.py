"""Grinder top-end proposal (7 Dec 2026): lifetime 'canes lifted' track + Saturday grinder items.
Reuses cane_economy_check.py's earning model. Event day 0 = 7 Dec; 3 Jan = day 34."""
import importlib.util
spec = importlib.util.spec_from_file_location("c", "cane_economy_check.py"); c = importlib.util.module_from_spec(spec); spec.loader.exec_module(c)
LADDER = [("Santa Hat", 40, 0), ("Gingerbread", 200, 0), ("Frost Titan", 750, 0), ("Frost Scarf", 400, 0),
          ("Candy Cane Aura", 800, 12), ("Blizzard Aura", 1500, 0), ("Blizzard Crown", 5000, 0),
          ("Sat 19 Dec grinder item", 2500, 19), ("Sat 26 Dec grinder item", 3500, 26), ("Sat 2 Jan item", 300, 33)]
TRACK = [("Winter Legend I", 5000), ("Winter Legend II", 10000), ("Winter Legend III", 20000)]
for rpm in (42, 30):
    print(f"\n== pace {rpm} reps/min ==")
    for kind in ("casual", "regular", "grinder"):
        canes, earned, claimed, bought, got, track = 0.0, 0.0, 0, set(), {}, {}
        for day in range(c.START, c.END + 1):
            if not c.plays(kind, day): continue
            inc = c.session(c.MINUTES[kind], rpm)
            for d in range(claimed + 1, min(day, 24) + 1): inc += c.CAL[d - 1]
            claimed = max(claimed, min(day, 24))
            canes += inc; earned += inc
            for n, goal in TRACK:
                if n not in track and earned >= goal: track[n] = day
            for n, p, o in LADDER:
                if n in bought or day < o: continue
                if canes >= p: canes -= p; bought.add(n); got[n] = day
                else: break
        print(f"{kind:8} earned by 6 Jan {earned:6.0f} | " + " | ".join(f"{n} {c.date(d)}" for n, d in {**got, **track}.items() if n.startswith(("Blizzard Crown","Sat","Winter"))) + f" | spare {canes:.0f}")
