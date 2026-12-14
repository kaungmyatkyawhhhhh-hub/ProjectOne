"""Locked giant-bot teaser (14 Dec 2026). Live v59 chain vs the same with a 'see the locked giant bot'
moment early on (one 'new' reward, ~1 s look, no walking). A model: it can't know how much a visible
goal really pulls a kid, so a weaker version (a 'step' reward) is shown too."""
import kidsim as k

base = k.v59(k.v58(k.v55(k.with_computer(k.LIVE))))
KW = dict(repeat_job=(17, 15, 40), ladder=k.LADDER, rivals=k.RIVALS, unlock_every=3)


def tease(steps, kind, after=2):
    s = list(steps)
    s.insert(after, ("see locked giant bot", 0, 1.0, (kind, 0), 0.0, "giant bot on a lift, 'OPENS WITH THE SMALL SHOP'"))
    return s


print("labels:", [s[0] for s in base][:8])
for med in (7, 11, 16):
    for label, steps in (("v59 live", base), ("+ teaser (strong: 'new')", tease(base, "new")),
                         ("+ teaser (weak: 'step')", tease(base, "step"))):
        name, stay, mq = k.run(label, steps, n=3000, median=med, **KW)
        print(f"patience {med:2}s {name:28} " + " ".join(f"{m}s {stay[m]*100:3.0f}%" for m in stay) + f"  median quit {mq:4.0f}s")
