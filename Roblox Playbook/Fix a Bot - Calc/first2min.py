"""First 2 minutes fix (14 Dec 2026). One change per version, cumulative, on the live v59 chain.
v67 already moved the spawn: first walk 13 -> 5 studs (measured)."""
import kidsim as k

KW = dict(repeat_job=(17, 15, 40), ladder=k.LADDER, rivals=k.RIVALS, unlock_every=3)
live = k.v59(k.v58(k.v55(k.with_computer(k.LIVE))))


def change(steps, name, **f):
    idx = {"walk": 1, "wait": 2, "confuse": 4}
    out = []
    for s in steps:
        if s[0] == name:
            s = list(s)
            for key, v in f.items():
                s[idx[key]] = v
            s = tuple(s)
        out.append(s)
    return out


def move_after(steps, names, anchor):
    moved = [s for s in steps if s[0] in names]
    rest = [s for s in steps if s[0] not in names]
    i = [s[0] for s in rest].index(anchor) + 1
    return rest[:i] + moved + rest[i:]


v = [("live v59", live)]
s = change(live, "test lift", walk=5); v.append(("A spawn by the bench (v67): first walk 13 -> 5", s))
s = change(s, "delivery wait", wait=3); v.append(("B delivery 8 s -> 3 s", s))
s = change(s, "delivery wait", walk=6); v.append(("C box lands by the computer: walk 20 -> 6", s))
s = change(s, "wet trial", wait=3); v.append(("D wet slope slip 5.8 s -> 3 s", s))
s = change(s, "walk to computer", confuse=.08); v.append(("E computer: goal arrow opens it on touch (no 'Use' hunt)", s))
s2 = move_after(s, {"dock test", "trim", "dock retest"}, "open box"); v.append(("F dock job after the rain kit (not before)", s2))

for med in (7, 11):
    print(f"\npatience {med}s")
    for label, steps in v:
        name, stay, mq = k.run(label, steps, n=3000, median=med, **KW)
        t, rain = 0, None
        for st in steps:
            t += 2 + st[1] / k.WALK_SPEED + st[2]
            if st[0] == "open box": rain = t
        print(f"  {name:58} 60s {stay[60]*100:3.0f}%  120s {stay[120]*100:3.0f}%  600s {stay[600]*100:3.0f}%  rain kit ~{rain:.0f}s")

# built in v69: A (v67) + B + D + E (C and F dropped: no gain)
built = change(change(change(change(live, "test lift", walk=5), "delivery wait", wait=3), "wet trial", wait=3), "walk to computer", confuse=.08)
built = change(built, "walk to computer 2", confuse=.06)
print("\nbuilt v69:")
for med in (7, 11, 16):
    name, stay, mq = k.run(f"v69 patience {med}", built, n=3000, median=med, **KW)
    base = k.run(f"v59 patience {med}", live, n=3000, median=med, **KW)[1]
    print(f"  patience {med:2}s  60s {base[60]*100:3.0f}% -> {stay[60]*100:3.0f}%   120s {base[120]*100:3.0f}% -> {stay[120]*100:3.0f}%   600s {base[600]*100:3.0f}% -> {stay[600]*100:3.0f}%")
