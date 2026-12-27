"""judge_trailer.py: measures the film that test_trailer.lua played, and draws top_view.png and poses.png. Called by test_trailer.py."""
import json, math, os, re
from collections import defaultdict
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import make_trailer

HERE = os.path.dirname(os.path.abspath(__file__))
CLOSE = {1, 2, 13}  # the storyboard wants the camera at the bumper, in the car, at the lamp
CAR = {"hero": (14.5, 6.3, 3.4), "taxi": (14.2, 5.3, 4.2), "patrol": (14.2, 5.3, 4.2)}
HUMAN = {  # degrees of the joint's Transform: x (swing), y (twist), z (sideways)
    "Neck": ((-60, 60), (-80, 80), (-45, 45)), "Waist": ((-60, 40), (-50, 50), (-35, 35)),
    "Shoulder": ((-70, 190), (-100, 100), (-190, 190)), "Elbow": ((-2, 155), (-1, 1), (-1, 1)), "Wrist": ((-75, 75), (-1, 1), (-1, 1)),
    "Hip": ((-45, 130), (-1, 1), (-60, 60)), "Knee": ((-155, 2), (-1, 1), (-1, 1)), "Ankle": ((-55, 45), (-1, 1), (-1, 1)),
}
INK, SOFT, GRID = "#22262b", "#6b737c", "#e3e6ea"
COL = {"cam": "#2a78d6", "hero": "#c98500", "taxi": "#c98500", "patrol": "#4a3aa7", "prop": "#8a9099", "man": "#d03b3b"}
bad = 0


def check(ok, what):
    global bad
    bad += not ok
    print(("ok    " if ok else "FAIL  ") + what)


def by(rows, key):
    out = defaultdict(list)
    for r in rows:
        out[tuple(r[i] for i in key) if isinstance(key, tuple) else r[key]].append(r)
    return out


def boxes_apart(a, b):
    """the gap between two standing boxes (x, z, look x, look z, length, width), below 0 = they touch"""
    best = -1e9
    for q in (a, b):
        f = np.array([q[2], q[3]]) / math.hypot(q[2], q[3])
        for axis in (f, np.array([-f[1], f[0]])):
            d = abs((b[0] - a[0]) * axis[0] + (b[1] - a[1]) * axis[1])
            for r in (a, b):
                g = np.array([r[2], r[3]]) / math.hypot(r[2], r[3])
                d -= abs(g @ axis) * r[4] / 2 + abs(np.array([-g[1], g[0]]) @ axis) * r[5] / 2
            best = max(best, d)
    return best


def measure(rows, D):
    shots = {s["n"]: s for s in D["shots"]}
    cam, car, prop = by(rows["cam"], 0), by(rows["car"], 0), by(rows["prop"], 0)
    check(sorted(r[0] for r in rows["begin"]) == list(range(1, 15)), "all 14 shots begin: " + " ".join(f"{r[1]:.3f}" for r in rows["begin"]))
    check(max(r[2] for r in rows["cut"]) < 0.1, f"camera at the {len(rows['cut'])} cut times: at most {max(r[2] for r in rows['cut']):.4f} studs and {max(r[3] for r in rows['cut']):.2f} degrees off the json (0.05 studs of that is the shake)")
    low = min((r[2 + 1] - r[9], r[0], r[1]) for r in rows["cam"] if len(r) > 10 and r[10] < 60 and r[0] != 10)
    check(low[0] > 0.7, f"lowest camera: {low[0]:.2f} studs over the road (shot {low[1]:.0f} at {low[2]:.2f})")
    print("      shot  studs/s min..max  worst change between 2 pictures  degrees/s max  nearest to a car's centre line  car off the middle of the picture")
    for n in sorted(cam):
        c = np.array([r[:9] for r in cam[n]])
        if n in (4, 6, 14):  # (the game's own cameras, the logo)
            continue
        dt = np.diff(c[:, 1])
        v = np.linalg.norm(np.diff(c[:, 2:5], axis=0), axis=1) / dt
        jump = np.abs(np.diff(v))
        ang = np.degrees(np.arccos(np.clip(np.sum(c[1:, 5:8] * c[:-1, 5:8], axis=1), -1, 1))) / dt
        jerk = np.abs(np.diff(ang))
        near, off = 1e9, 0
        for r in car.get(n, []):
            L = CAR[r[2]][0] / 2
            bx, by_, bz = r[8], r[9], r[10]
            near = min(near, math.hypot(math.hypot(bx, by_), max(0, abs(bz) - L)))
        when = {r[1]: r for r in car.get(n, []) if r[2] != "patrol"}
        for r in cam[n]:
            if r[1] in when:
                k = when[r[1]]
                d = np.array([k[3] - r[2], k[4] + 2 - r[3], k[5] - r[4]])
                off = max(off, math.degrees(math.acos(np.clip(d @ np.array(r[5:8]) / np.linalg.norm(d), -1, 1))))
        print(f"      {n:4.0f}  {v.min():7.1f} .. {v.max():6.1f}  {jump.max():18.2f}  {ang.max():25.0f}  " + (f"{near:20.1f}  {off:26.0f}" if near < 1e8 else "              no car"))
        check(jump.max() < 2 + 0.06 * v.max(), f"shot {n:.0f}: the camera's speed has no jump")
        check(n == 1 or jerk.max() < 12, f"shot {n:.0f}: the camera's turning has no jump ({jerk.max():.1f} degrees/s between 2 pictures)")
        if near < 1e8:
            check(n in CLOSE or near > 5, f"shot {n:.0f}: the camera stays {near:.1f} studs from the car's centre line" + (" (as the storyboard wants)" if n in CLOSE else ""))
    # nothing drives through anything, no camera in a box
    worst = (1e9, "")
    for n in set(car) | set(prop):
        t = defaultdict(list)
        for r in car.get(n, []):
            L, W, H = CAR[r[2]]
            t[r[1]].append((r[2], (r[3], r[5], r[6], r[7], L, W), r[4], H))
        for r in prop.get(n, []):
            t[r[1]].append((r[2], (r[3], r[5], r[6], r[7], r[8], r[9]), r[4], 9))
        eye = {r[1]: r for r in cam[n]}
        for when, things in t.items():
            for i, a in enumerate(things):
                for b in things[i + 1:]:
                    g = boxes_apart(a[1], b[1])
                    if g < worst[0]:
                        worst = (g, f"shot {n:.0f} at {when:.2f}: {a[0]} and {b[0]}")
                e = eye[when]
                if n not in (2, 6) and e[3] < a[2] + a[3] and boxes_apart((e[2], e[4], 1, 0, 0.5, 0.5), a[1]) < 0.3:
                    check(False, f"shot {n:.0f} at {when:.2f}: the camera is in the {a[0]}")
    check(worst[0] > 0.8, f"cars and props never touch, the smallest gap is {worst[0]:.1f} studs ({worst[1]})")
    # the car goes where it points, at the speed it shows
    for (n, who), r in by(rows["car"], (0, 2)).items():
        a = np.array([[x[1], x[3], x[5], x[6], x[7], x[11]] for x in r])
        d, dt = np.diff(a[:, 1:3], axis=0), np.diff(a[:, 0])
        v = np.linalg.norm(d, axis=1) / dt
        k = v > 5
        if k.any():
            u, h = d[k] / np.linalg.norm(d[k], axis=1)[:, None], a[1:][k][:, 3:5]
            h = h / np.linalg.norm(h, axis=1)[:, None]
            crab = np.degrees(np.arccos(np.clip(np.sum(u * h, axis=1), -1, 1))).max()
            check(crab < (13 if n == 5 else 3), f"shot {n:.0f} {who}: {v.min():.0f} to {v.max():.0f} studs/s, nose at most {crab:.1f} degrees off its way" + (" (the slide)" if n == 5 else "") + f", speed for the wheels {np.abs(a[1:, 5] - v).max():.1f} off, steering {min(x[12] for x in r):.2f} to {max(x[12] for x in r):.2f}, roll {max(abs(x[14]) for x in r):.1f}")
    # hidden things
    check(not rows["hud"], f"HUD, menus and name tags are hidden in every picture ({len(rows['hud'])} with something)")
    check(not rows["glare"], "the lamps' glare stays")
    city = by(rows["city"], 0)
    far = {n for n, s in shots.items() if s.get("traffic") == "far"}
    check(all(r[2] == 1 for n in far for r in city.get(n, []) if r[6] < 40) and any(r[6] < 40 for n in far for r in city.get(n, [])) and all(r[3] == 0 for n in city for r in city[n]), "a car of the game's traffic that comes near is hidden, the far ones stay")
    check(all(r[4] == 1 for r in city.get(7, [])) and all(r[5] == 0 for n in city for r in city[n]), "the parked car in the place of the getaway car is hidden, the others stay")
    # doors
    door = {(r[0], round(r[1], 2)): r for r in rows["door"]}
    d7, d11 = [r for r in rows["door"] if r[0] == 7], [r for r in rows["door"] if r[0] == 11]
    check(abs(d7[0][2] - 65) < 1 and d7[-1][2] < 3 and d7[-1][3] == 0, f"shot 7: the driver's door is open ({d7[0][2]:.0f} degrees) and shut at the end ({d7[-1][2]:.1f})")
    check(abs(d11[0][2]) < 1 and abs(d11[-1][2] - 65) < 1 and abs(d11[-1][3] - 65) < 1, "shot 11: both doors go up")
    # people
    limits = defaultdict(lambda: [1e9, -1e9])
    for n, t, who, j, *a in rows["joint"]:
        kind = re.sub("Left|Right", "", j)
        if kind in HUMAN:
            for i in range(3):
                q = limits[kind, i]
                q[0], q[1] = min(q[0], a[i]), max(q[1], a[i])
    out = [f"{k} {'xyz'[i]} {lo:.0f}..{hi:.0f}" for (k, i), (lo, hi) in limits.items() if lo < HUMAN[k][i][0] or hi > HUMAN[k][i][1]]
    check(not out, "joints inside human limits: " + (", ".join(out) or ", ".join(f"{k} {limits[k, 0][0]:.0f}..{limits[k, 0][1]:.0f}" for k in HUMAN)))
    # no joint snaps
    fast = (0, "")
    for (n, who, j), r in by(rows["joint"], (0, 2, 3)).items():
        for a, b in zip(r, r[1:]):
            for i in (4, 6):
                w = abs((b[i] - a[i] + 180) % 360 - 180) / max(b[1] - a[1], 1e-6)
                if w > fast[0] and abs(b[5]) < 80:
                    fast = (w, f"{j} in shot {n:.0f} at {b[1]:.2f}")
    check(fast[0] < 1500, f"fastest joint: {fast[0]:.0f} degrees/s ({fast[1]})")
    # feet
    sole = by(rows["sole"], (0, 2))
    low = min(r[3] for r in rows["sole"] if not (r[0] == 7 and r[1] > 14 or r[0] == 12))
    still = {(n, x): [r for r in sole[n, x] if n == 11 or r[1] < 4.55] for n in (3, 11) for x in ("Left", "Right")}  # (shot 3: until he runs)
    check(low > -0.02, f"no foot under the ground (lowest {low:.3f}, not counted in the seat and on the cable), standing people's feet at most {max(r[3] for v in still.values() for r in v):.3f} over it")
    slips, stands = [], []
    for side in ("Left", "Right"):
        run = [r for r in sole[7, side] if r[1] < 13.596]
        cur = None
        for a, b in zip(run, run[1:]):
            if a[3] < 0.02 and b[3] < 0.02:
                i, y = ((4, 5), 8) if a[8] <= a[9] else ((6, 7), 9)
                step = math.hypot(b[i[0]] - a[i[0]], b[i[1]] - a[i[1]])
                if cur is None:
                    cur = [a[1], 0, (a[4] + a[6]) / 2, (a[5] + a[7]) / 2]
                    stands.append(cur)
                cur[1] += step
                cur.append(b[1])
            else:
                cur = None
    stands.sort()
    path = shots[7]["people"][0]["path"]
    root = [r for r in rows["root"] if r[0] == 7 and r[1] < 13.6]
    long = sum(math.dist((a[3], a[5]), (b[3], b[5])) for a, b in zip(root, root[1:]))
    steps = [math.dist(a[2:4], b[2:4]) / 2 for a, b in zip(stands, stands[2:])]  # (from a foot to the same foot: two steps)
    print("      run: feet on the ground at " + ", ".join(f"{s[0]:.2f}..{s[-1]:.2f} (slides {s[1]:.2f})" for s in stands) + "; steps " + ", ".join(f"{s:.2f}" for s in steps) + f"; the way {long:.2f} studs")
    check(stands and max(s[1] for s in stands) < 0.35, f"the runner's standing foot slides at most {max(s[1] for s in stands):.2f} studs")
    check(abs(4 * np.mean(steps) - long) < 1, f"4 steps x {np.mean(steps):.2f} = {4 * np.mean(steps):.1f} studs, his way is {long:.1f}")
    for n in (3, 11):
        for side in ("Left", "Right"):
            r = still[n, side]
            if max(x[3] for x in r) < 0.05:
                go = math.dist((r[0][4], r[0][5]), (r[-1][4], r[-1][5]))
                check(go < 0.6, f"shot {n}: the {side.lower()} foot moves {go:.2f} studs on the ground")
    bag = [r[3] for r in rows["bag"]]
    check(min(bag) > -0.02, f"the bag stays over the ground (lowest {min(bag):.2f})")
    # holy places: no police, robbery or money there
    text = open(os.path.join(HERE, "..", "..", "src", "shared", "HolyPlaces.lua"), encoding="utf-8").read()
    num = [float(x) for x in re.findall(r"\d+(?:\.\d+)?", re.search(r"local C = \{(.*?)\}", text, re.S)[1])]
    holy = list(zip(num[::3], num[1::3], num[2::3]))
    if holy:
        pts = [(r[3], r[5], r[0]) for r in rows["car"] if r[0] in (7, 8, 9)] + [(34614.1, 27660.7, 6)]
        gap = min((math.hypot(x - h[0], z - h[1]) - h[2], n) for x, z, n in pts for h in holy)
        check(gap[0] > 0, f"police and robbery are {gap[0]:.0f} studs outside the nearest of {len(holy)} holy places (shot {gap[1]:.0f})")
    else:
        check(False, "HolyPlaces.lua is not read, look at its format")


def solids():
    """every solid box of the prison in its own plan: (name, low corner, high corner, see-through)"""
    out = []
    for part in ("cells", "walls", "rooms", "yard"):
        for b in json.load(open(os.path.join(HERE, "..", "prison_kit", f"plan_{part}.json"), encoding="utf-8"))["solid"]:
            if not b.get("clear"):  # (clear = only there so that nobody climbs over the wall; the game lets the rider through too)
                out.append((b["n"], np.array(b["lo"], float), np.array(b["hi"], float), bool(b.get("glass"))))
    return out


def gap(p, lo, hi):
    """how far a point is from a box, below 0 = in it"""
    d = np.maximum(lo - p, p - hi)
    return float(np.linalg.norm(np.maximum(d, 0))) if d.max() > 0 else float(d.max())


def crosses(a, b, lo, hi):
    """does the line from a to b go through the box"""
    t0, t1 = 0.0, 1.0
    for i in range(3):
        w = b[i] - a[i]
        if abs(w) < 1e-9:
            if a[i] < lo[i] or a[i] > hi[i]:
                return False
            continue
        s, e = sorted(((lo[i] - a[i]) / w, (hi[i] - a[i]) / w))
        t0, t1 = max(t0, s), min(t1, e)
    return t0 < t1


def prison(rows, D):
    """shots 3 and 12 in the prison's own plan. Gives what top_view draws"""
    at = np.array(make_trailer.prison()((0, 0, 0)))
    axes = np.array([make_trailer.prison()(e, True) for e in np.eye(3)])
    plan = lambda p, way=False: axes @ (np.array(p, float) - (0 if way else at))
    boxes, out = solids(), {}
    text = open(os.path.join(make_trailer.ROOT, "src", "shared", "PrisonData.lua"), encoding="utf-8").read()
    num = lambda s: [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?", s)]
    C = re.search(r"J\.Cable = \{(.*?)\n\}", text, re.S)[1]
    frm, to = (np.array(num(re.search(k + r" = v\((.*?)\)", C)[1])) for k in ("From", "To"))
    lift, secs = (num(re.search(k + r" = ([\d.]+)", C)[1])[0] for k in ("Lift", "Seconds"))
    slide = num(re.search(r"DoorSlide = ([\d.]+)", text)[1])[0]
    jail = by(rows["jail"], (0, 2))
    body = by(rows["body"], (0, 1))
    for n in (3, 12):
        cam = [(r[1], plan(r[2:5]), plan(r[5:8], True), r[8]) for r in rows["cam"] if r[0] == n]
        door = {r[1]: plan(r[3:6])[0] for r in jail.get((3, "door"), [])} if n == 3 else {}
        # the camera, also between two pictures, stays clear of every wall
        near = min((gap(a[1] + (b[1] - a[1]) * k, lo, hi), a[0], name) for a, b in zip(cam, cam[1:]) for k in (0, .25, .5, .75) for name, lo, hi, _ in boxes)
        check(near[0] > 0.6, f"shot {n}: the camera is never nearer than {near[0]:.1f} studs to a wall or a thing ({near[2]} at {near[1]:.2f})")
        # the man: every piece of his body against every box, and against the door that slides
        men = {t: {r[3]: plan(r[4:7]) for r in b} for (m, t), b in body.items() if m == n}
        thick = {"LowerTorso": .5, "UpperTorso": .5, "Head": .55, "LeftHand": .15, "RightHand": .15, "LeftFoot": .15, "RightFoot": .15}
        worst, slot = (9, 0, "", ""), (9, 0, "")
        times = sorted(men)
        for t, u in zip(times, times[1:]):
            for part, p in men[t].items():
                r = thick.get(part, .45)
                for k in (0, .5):
                    q = p + (men[u][part] - p) * k
                    worst = min([worst] + [(gap(q, lo, hi) - r, t, part, name) for name, lo, hi, _ in boxes if name not in ("Floor", "PrisonGround")])
                    if door:
                        x = door[t] + (door[u] - door[t]) * k
                        slot = min(slot, (gap(q, np.array((x - 2.65, .4, 141.27)), np.array((x + 2.65, 9.4, 141.57))) - min(r, .3), t, part))
        check(worst[0] > -0.05, f"shot {n}: he never touches a wall or a thing (nearest {worst[0]:.2f} studs: {worst[2]} and {worst[3]} at {worst[1]:.2f})")
        # what the picture shows: his head and chest inside it, over the lowest 15 %, and nothing in front of him
        low, side, hidden = (9, 0), (0, 0), {}
        for t, eye, look, fov in cam:
            if t not in men:
                continue
            z = look / np.linalg.norm(look)
            x = np.cross(z, (0, 1, 0))
            x /= np.linalg.norm(x)
            y, h = np.cross(x, z), math.tan(math.radians(fov / 2))
            for part in ("Head", "UpperTorso"):
                w = men[t][part] - eye
                low = min(low, ((w @ y) / (w @ z) / h / 2 + .5 if w @ z > 0 else -9, t))
                side = max(side, (abs(w @ x) / (w @ z) / h / (16 / 9) if w @ z > 0 else 9, t))
            for name, lo, hi, glass in boxes:
                if not glass and crosses(eye, men[t]["Head"], lo, hi):
                    hidden.setdefault(name, t)
        check(low[0] > .15 and side[0] < .85, f"shot {n}: his head and chest are in the picture, never lower than {low[0] * 100:.0f} % of its height ({low[1]:.2f}), at most {side[0] * 100:.0f} % of the way to its side ({side[1]:.2f})")
        check(not hidden, f"shot {n}: nothing stands between the camera and his face " + ", ".join(f"{k} at {v:.2f}" for k, v in hidden.items()))
        if n == 3:
            check(slot[0] > -0.1, f"shot 3: the sliding door never goes through him (nearest, with his fingers round the bars, {slot[0]:.2f} studs: {slot[2]} at {slot[1]:.2f})")
            shut = [t for t in sorted(door) if abs(door[t] + 358.5) < .01]
            full = [t for t in sorted(door) if abs(door[t] + 358.5 + slide) < .01]
            check(shut[0] < 3.77 and 4.19 < shut[-1] < 4.24 and 4.74 < full[0] < 4.8 and full[-1] > 5.6, f"shot 3: his door stands shut until {shut[-1]:.3f} (the beat is 4.219), is open at {full[0]:.3f} and stays open")
            grip = max(abs(men[t][s + "Hand"][2] - 141.32) for t in times if t < 4.2 for s in ("Left", "Right"))
            height = [men[t][s + "Hand"][1] for t in times if t < 4.2 for s in ("Left", "Right")]
            check(grip < .3 and min(height) > 5 and max(height) < 6.7, f"shot 3: his hands are at the bars until the beat (at most {grip:.2f} studs from them), over the door's plate (4.95) and under its rail (6.9): {min(height):.2f} to {max(height):.2f}")
            speed = [np.linalg.norm((men[b]["LowerTorso"] - men[a]["LowerTorso"])[[0, 2]]) / (b - a) for a, b in zip(times, times[1:])]
            check(max(speed) < 27, f"shot 3: he runs at most {max(speed):.0f} studs/s (the game's sprint is 25.6)")
        else:
            start = D["shots"][11]["people"][0]["start"]

            def cable(t):
                k = min(max((t - start - lift) / (secs - lift), 0), 1)
                return frm + (to - frm) * k * k * (3 - 2 * k)
            off = max(np.linalg.norm(plan(r[3:6]) - cable(r[1])) for r in jail[12, "handle"][1:])  # (every figure is one picture late in the first picture of a shot)
            check(off < .02, f"shot 12: the handle is where the game has it (PrisonData.cableAt, at most {off:.3f} studs off)")
            bar = {r[1]: plan(r[3:6]) for r in jail[12, "bar"]}
            hands = max(np.linalg.norm((men[t][s + "Hand"] - bar[t])[:2]) for t in times for s in ("Left", "Right"))
            wide = [abs(men[t][s + "Hand"][2] - 156) for t in times for s in ("Left", "Right")]
            check(hands < .3 and min(wide) > .4 and max(wide) < 1.5, f"shot 12: both hands are on the bar ({hands:.2f} studs off it, {min(wide):.2f} to {max(wide):.2f} from its middle, the red grips go from 0.42 to 1.47)")
            over = next(t for t in times if men[t]["LowerTorso"][0] < -429.2)
            pool = {r[1]: plan(r[3:6]) for r in jail[12, "pool"]}
            seen = min(np.linalg.norm((pool[t] - men[t]["LowerTorso"])[[0, 2]]) for t in times)
            left = min((np.linalg.norm((pool[t] - frm)[[0, 2]]), t) for t in times)
            check(abs(over - 23.438) < .1 and seen > 12, f"shot 12: he is over the wall at {over:.2f} (the beat is 23.438); the lamp's circle (12) never gets nearer than {seen:.0f} studs to him, it is {left[0]:.0f} from the cable's start at {left[1]:.2f}")
        out[n] = (cam, men, door)
    return out, boxes


def top_view(rows, D, jail):
    shots = {s["n"]: s for s in D["shots"]}
    cam, car, prop, root = by(rows["cam"], 0), by(rows["car"], (0, 2)), by(rows["prop"], (0, 2)), by(rows["root"], 0)
    fig, axes = plt.subplots(2, 4, figsize=(22, 13), dpi=80)
    fig.suptitle("Myanmar City trailer from above: the camera (blue, arrows = where it looks) and the cars, with the video's seconds", fontsize=16, color=INK)
    for ax, n in zip(axes.flat, (1, 5, 7, 8, 9, 13)):
        c = np.array([r[:9] for r in cam[n]])
        f = shots[n]["from"]
        wide = n not in (5, 7)
        # north is up: x to the right, -z up
        marks = np.linspace(0, len(c) - 1, 6).astype(int)
        def way(r, colour, name, size, side, few=False):
            a = np.array([[q[1], q[3], q[5], q[6], q[7]] for q in r])
            ax.plot(a[:, 1], -a[:, 2], color=colour, lw=2, label=name)
            for i in marks:
                i = min(i, len(a) - 1)
                x, z = a[i, 1], a[i, 2]
                u = a[i, 3:5] / np.linalg.norm(a[i, 3:5])
                L, W = size
                box = [(x + u[0] * p * L / 2 - u[1] * q * W / 2, -(z + u[1] * p * L / 2 + u[0] * q * W / 2)) for p, q in ((1, 1), (1, -1), (-1, -1), (-1, 1))]
                ax.add_patch(plt.Polygon(box, fc=colour, ec="white", lw=0.8, alpha=0.75))
                if np.ptp(a[:, 2]) < 1:
                    ax.annotate("stands still", (x, -z), xytext=(0, -52), textcoords="offset points", ha="center", va="center", fontsize=8, color="white")
                    break
                if not few or i in (marks[0], marks[-1]):
                    ax.annotate(f"{a[i, 0]:.2f}", (x, -z), xytext=(side * (24 if wide else 16), 0), textcoords="offset points", ha="left" if side > 0 else "right", va="center", fontsize=8, color=colour)
        for (m, who), r in prop.items():
            if m == n:
                way(r, COL["prop"], {"Traffic_D_ybs": "bus", "Traffic_H_carry": "truck"}.get(who, "white saloon"), (r[0][8], r[0][9]), -1 if "ybs" in who else 1, True)
        for (m, who), r in car.items():
            if m == n:
                way(r, COL[who], who, CAR[who][:2], 1, n in (8, 9) and who == "patrol")
        ax.plot(c[:, 2], -c[:, 4], color=COL["cam"], lw=2, label="camera")
        span = max(np.ptp(np.r_[c[:, 2], [r[3] for r in rows["car"] if r[0] == n]]), np.ptp(np.r_[c[:, 4], [r[5] for r in rows["car"] if r[0] == n]]))
        for i in marks:
            ax.plot(c[i, 2], -c[i, 4], "o", ms=6, color=COL["cam"], mec="white")
            ax.annotate("", (c[i, 2] + c[i, 5] * span * 0.09, -c[i, 4] - c[i, 7] * span * 0.09), (c[i, 2], -c[i, 4]), arrowprops=dict(arrowstyle="->", color=COL["cam"], lw=1.4))
            ax.annotate(f"{c[i, 1]:.2f}", (c[i, 2], -c[i, 4]), xytext=(-9, 0), textcoords="offset points", ha="right", va="center", fontsize=8, color=COL["cam"])
        if n == 7:
            r = np.array([[q[1], q[3], q[5]] for q in root[7]])
            ax.plot(r[:, 1], -r[:, 2], color=COL["man"], lw=2, label="the runner")
            for i in np.linspace(0, len(r) - 1, 6).astype(int):
                ax.plot(r[i, 1], -r[i, 2], "o", ms=5, color=COL["man"], mec="white")
                ax.annotate(f"{r[i, 0]:.2f}", (r[i, 1], -r[i, 2]), xytext=(8, 0), textcoords="offset points", fontsize=8, va="center", color=COL["man"])
        ax.set_title(f"shot {n}: {f:g} to {shots[n]['to']:g} s" + (" (x drawn 3 times as wide)" if wide else ""), fontsize=12, color=INK, loc="left")
        ax.set_aspect(1 / 3 if wide else 1, adjustable="datalim")
        ax.margins(0.12)
        ax.grid(color=GRID, lw=0.7)
        ax.set_axisbelow(True)
        ax.ticklabel_format(useOffset=False, style="plain")
        ax.tick_params(labelsize=8, colors=SOFT, length=0)
        ax.locator_params(nbins=5)
        ax.set_xlabel("x (studs)", fontsize=8, color=SOFT)
        ax.set_ylabel("-z (studs, north is up)", fontsize=8, color=SOFT)
        for s in ax.spines.values():
            s.set_visible(False)
        ax.legend(fontsize=9, frameon=False, loc="best", labelcolor=INK)
    # the two shots in the prison, in its own plan: the front is down, +X is left
    for ax, n, (x0, x1, z0, z1), high in ((axes.flat[6], 3, (-376, -326, 125, 173), (1, 9)), (axes.flat[7], 12, (-504, -388, 104, 208), (-1, 60))):
        cam, men, door = jail[0][n]
        for name, lo, hi, glass in jail[1]:
            if hi[1] > high[0] and lo[1] < high[1] and hi[0] > x0 and lo[0] < x1 and hi[2] > z0 and lo[2] < z1 and name not in ("Floor", "PrisonGround"):
                ax.add_patch(plt.Rectangle((lo[0], lo[2]), hi[0] - lo[0], hi[2] - lo[2], fc=GRID if glass or n == 12 else SOFT, ec=SOFT, lw=0.6))
        times = sorted(men)
        for who, colour, way in (("camera", COL["cam"], [(c[0], c[1]) for c in cam]), ("the man", COL["man"], [(t, men[t]["LowerTorso"]) for t in times])):
            ax.plot([p[0] for _, p in way], [p[2] for _, p in way], color=colour, lw=2, label=who)
            for i in np.linspace(0, len(way) - 1, 6).astype(int):
                t, p = way[i]
                ax.plot(p[0], p[2], "o", ms=6, color=colour, mec="white")
                ax.annotate(f"{t:.2f}", (p[0], p[2]), xytext=(0, -12 if who == "camera" else 8), textcoords="offset points", ha="center", fontsize=8, color=colour)
        for i in np.linspace(0, len(cam) - 1, 6).astype(int):
            _, p, w, _ = cam[i]
            ax.annotate("", (p[0] + w[0] * (x1 - x0) * .1, p[2] + w[2] * (x1 - x0) * .1), (p[0], p[2]), arrowprops=dict(arrowstyle="->", color=COL["cam"], lw=1.4))
        if n == 3:
            for x, a in ((door[min(door)], .9), (door[max(door)], .4)):
                ax.plot([x - 2.65, x + 2.65], [141.42] * 2, color=COL["hero"], lw=4, alpha=a, label="his door (dark = shut)" if a > .5 else None)
        else:
            ax.add_patch(plt.Rectangle((-476 - 3.15, 176 - 7.25), 6.3, 14.5, fc=COL["hero"], label="his car"))
        ax.set_xlim(x1, x0), ax.set_ylim(z0, z1)
        ax.set_aspect("equal")
        ax.set_title(f"shot {n}: {D['shots'][n - 1]['from']:g} to {D['shots'][n - 1]['to']:g} s, in the prison's own plan", fontsize=12, color=INK, loc="left")
        ax.tick_params(labelsize=8, colors=SOFT, length=0)
        for s in ax.spines.values():
            s.set_visible(False)
        ax.legend(fontsize=9, frameon=False, loc="best", labelcolor=INK)
    fig.tight_layout(rect=(0, 0, 1, 0.96))
    fig.savefig(os.path.join(HERE, "top_view.png"), facecolor="white")
    plt.close(fig)


BONES = [("LowerTorso", "UpperTorso", INK), ("UpperTorso", "Head", INK),
         ("UpperTorso", "LeftUpperArm", "l"), ("LeftUpperArm", "LeftLowerArm", "l"), ("LeftLowerArm", "LeftHand", "l"),
         ("UpperTorso", "RightUpperArm", "r"), ("RightUpperArm", "RightLowerArm", "r"), ("RightLowerArm", "RightHand", "r"),
         ("LowerTorso", "LeftUpperLeg", "l"), ("LeftUpperLeg", "LeftLowerLeg", "l"), ("LeftLowerLeg", "LeftFoot", "l"),
         ("LowerTorso", "RightUpperLeg", "r"), ("RightUpperLeg", "RightLowerLeg", "r"), ("RightLowerLeg", "RightFoot", "r")]


def poses(rows, D):
    side = {"l": COL["cam"], "r": COL["hero"]}
    fig, axes = plt.subplots(6, 8, figsize=(20, 16.5), dpi=80)
    fig.suptitle("The animations as they come out of the player (blue = left, yellow = right, grey line = ground; the slide is seen from behind the car, cross = the driver's eyes)", fontsize=14, color=INK)
    body, root, sole, arm = by(rows["body"], (0, 1)), by(rows["root"], (0, 1)), by(rows["sole"], (0, 1)), by(rows["arm"], 1)
    plans = [("grip_the_bars, run_out", 3, 3.75, 5.62, "side"), ("run_bag_look_back", 7, 12.66, 13.58, "side"), ("slide_into_seat", 7, 13.6, 14.28, "back"), ("lean_crossed_arms", 11, 20.63, 22.49, "side"), ("on the cable", 12, 22.5, 25.3, "side"), ("hand_on_wheel", 2, 1.88, 3.74, "wheel")]
    for line, (name, n, t0, t1, view) in zip(axes, plans):
        times = sorted(k[1] for k in (body if view != "wheel" else {(2, t): 0 for t in arm}) if k[0] == n and t0 <= k[1] <= t1)
        for ax, i in zip(line, np.linspace(0, len(times) - 1, 8).astype(int)):
            t = times[i]
            ax.set_aspect("equal")
            ax.set_xticks([]), ax.set_yticks([])
            for s in ax.spines.values():
                s.set_visible(False)
            ax.set_title(f"{t:.2f} s", fontsize=10, color=SOFT)
            if view == "wheel":  # as the driver sees it: the rim, the arms to the hands
                r = arm[t]
                m = r[0][12:15]
                ax.add_patch(plt.Circle((m[0], m[1]), 0.55, fill=False, ec=SOFT, lw=2))
                for q in r:
                    colour = side["l" if q[2] == "L" else "r"]
                    ax.plot([q[9], q[6]], [q[10], q[7]], color=colour, lw=6, solid_capstyle="round")
                    ax.plot(q[6], q[7], "o", ms=9, color=colour, mec="white")
                ax.set_xlim(m[0] - 1.7, m[0] + 1.7), ax.set_ylim(m[1] - 1.2, m[1] + 1.6)
                continue
            _, _, _, x0, y0, z0, fx, fz = root[n, t][0]
            size = math.hypot(fx, fz)
            fx, fz = fx / size, fz / size
            if view == "side":
                go = lambda x, y, z: ((x - x0) * fx + (z - z0) * fz, y - y0)
            else:  # from behind the car: he comes from its left, the car is the yellow field, the cross his place
                cx, _, cz = D["shots"][6]["cars"][0]["path"][0][1:]
                hx, hz = D["shots"][6]["cars"][0]["face"]
                s = math.hypot(hx, hz)
                hx, hz = hx / s, hz / s
                go = lambda x, y, z: (-(x - cx) * hz + (z - cz) * hx, y - y0)
            p = {r[3]: go(*r[4:7]) for r in body[n, t]}
            for a, b, c in sorted(BONES, key=lambda b: b[2] == "l"):
                ax.plot([p[a][0], p[b][0]], [p[a][1], p[b][1]], color=side.get(c, c), lw=5 if c == INK else 4, solid_capstyle="round")
            for r in sole[n, t]:
                a, b = go(r[4], y0 + r[8], r[5]), go(r[6], y0 + r[9], r[7])
                ax.plot([a[0], b[0]], [a[1], b[1]], color=side["l" if r[2] == "Left" else "r"], lw=4, solid_capstyle="round")
            ax.add_patch(plt.Circle(p["Head"], 0.55, color=INK))
            if view == "side":
                ax.set_xlim(-2.9, 2.9)
            else:
                ax.set_xlim(-8, 1.5)
                ax.axvspan(-3.15, 3.15, color=COL["hero"], alpha=0.15)
                ax.plot(-1.25, 1.7 + 1.05, "x", color=COL["man"])
            ax.set_ylim(-0.4, 6.4)
            ax.axhline(0, color=SOFT, lw=1.2)
        line[0].set_ylabel(name.replace("_", " ") + f"\n(shot {n})", fontsize=11, color=INK)
    fig.tight_layout(rect=(0, 0, 1, 0.96))
    fig.savefig(os.path.join(HERE, "poses.png"), facecolor="white")
    plt.close(fig)


def main(rows, D, here):
    measure(rows, D)
    top_view(rows, D, prison(rows, D))
    poses(rows, D)
    return bad
