"""GYM ARC: skin perks (7 Dec 2026, payer-conversion). Owner: "players wont buy if its look only".
The 6 Robux alter skins (149-299) get a perk while worn and move from a hidden Inventory tab into the Store.
Modelled on the tricks_sim base (all v2929 levers at their LOW guess) by changing the "Skins + Aura Pack" offer:
 - look only, hidden tab (today): value 0.9, impulse 0.3
 - perks only:               value 1.15 (a stat kids understand), impulse 0.3
 - Store only:               value 0.9, impulse 0.45
 - perks + Store:            value 1.15, impulse 0.45
 - + repeat buying (collect/switch: perks differ, so a 2nd/3rd skin has a reason): kind repeat for skins
Rose Gold sold 8 in 7 days from the hidden tab (owner's dashboard read via the founder). Guesses, read the size.
"""
import sys
sys.argv = ["x"]
import tricks_sim as T
q = T.S.q

def skins(value, impulse, repeat=False):
    def f(m):
        for x in T.LEVERS: x[2](m)
        o = T.o(m, "Skins + Aura Pack")
        o["value"], o["impulse"] = value, impulse
        if repeat: o["kind"] = "repeat"; o["impulse"] = impulse * 0.5
    return f

for peak in (False, True):
    base = T.run(skins(0.9, 0.3), peak)
    be = q([r["earned"] for r in base], .5)
    print(f"\n=== {'AD PEAK' if peak else 'TODAY'}: v2929 low base {be:,.0f} R$ / 30 d ===")
    for label, fn in [("perks only", skins(1.15, 0.3)), ("Store only", skins(0.9, 0.45)), ("perks + Store", skins(1.15, 0.45)),
                      ("perks + Store + collect (2nd skin)", skins(1.15, 0.45, True))]:
        e = [r["earned"] / be - 1 for r in T.run(fn, peak)]
        print(f"  {label:38} {q(e,.5):+6.1%} ({q(e,.1):+.0%}..{q(e,.9):+.0%})")
