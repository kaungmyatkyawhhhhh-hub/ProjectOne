"""Where kids quit on the live chain (v59 steps + queue/ladder/rivals/unlocks), 14 Dec 2026."""
import random, math
import kidsim as k

steps = k.v59(k.v58(k.v55(k.with_computer(k.LIVE))))
KW = dict(repeat_job=(17, 15, 40), ladder=k.LADDER, rivals=k.RIVALS, unlock_every=3)
print("steps:", " > ".join(s[0] for s in steps))
t = 0
for s in steps:
    t += 2 + s[1] / k.WALK_SPEED + s[2]
    if s[0] in ("open box", "rain kit pad", "buy shop pad", "send"):
        print(f"  a kid who never hesitates reaches '{s[0]}' at ~{t:.0f}s")
for med in (7, 11, 16):
    name, stay, mq = k.run(f"live, patience {med}s", steps, n=3000, median=med, **KW)
    print(f"{name:22} " + " ".join(f"{m}s {stay[m]*100:3.0f}%" for m in stay) + f"  median quit {mq:.0f}s")
    top = sorted(k.LAST_PLACES[name].items(), key=lambda kv: -kv[1])[:8]
    print("   quit at: " + ", ".join(f"{p} {v/30:.1f}%" for p, v in top))
