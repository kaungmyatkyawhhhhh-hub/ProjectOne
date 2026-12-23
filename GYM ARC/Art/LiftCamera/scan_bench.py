"""Bench view: today's view and every candidate against the same rules. Bench space: head toward -z, feet +z, y up, floor 0 (map copy of 23 Dec 02:34).
az = degrees from the feet direction (0 = feet end, 180 = head end); el = degrees above; the camera looks at focus = root + 1.5 up the body (Roblox) + offset (h toward the head, o out of the chest)."""
import numpy as np, itertools, sys
FOV = 70; ASPECTS = {'PC 16:9': 16/9, 'phone 19.5:9': 19.5/9, 'tablet 4:3': 4/3}
def body(s):  # Lie pose: root (0, 2.35, -.9), chest up; parts along the body from the root, scaled
    r = np.array([0, 2.35, -.9]); at = lambda up, out=0, x=0: r + np.array([x * s, out * s, -up * s])
    sh = at(.75); P = dict(hips=at(-.8), hipsLow=at(-1.15), chest=at(.35, .5), face=at(1.55, .55), crown=at(2.1)); G = 1.45 * s
    bars = [np.array([0, sh[1] + 2.05 * s, sh[2]]), np.array([0, 2.35 + .85 * s, -.9 - .25 * s])]; bars.insert(1, (bars[0] + bars[1]) / 2); return P, bars, G, r
def boxes(bar, R=1.15):  # own plates, posts, the neighbours' bars and plates (9 studs each side), as (centre, half)
    B = [((sd * 3.2, bar[1], bar[2]), (.75, R, R)) for sd in (-1, 1)] + [((sd * 1.9, 2.45, -2.3), (.2, 2.5, .2)) for sd in (-1, 1)]
    for n in (-9, 9): B += [((n + sd * 3.2, 4.4, -2.05), (.75, R, R)) for sd in (-1, 1)] + [((n + sd * 1.9, 2.45, -2.3), (.2, 2.5, .2)) for sd in (-1, 1)]
    return [(np.array(c), np.array(h)) for c, h in B]
def hit(a, b, bx):
    d = b - a; c, h = bx
    with np.errstate(divide='ignore', invalid='ignore'): t = np.stack([(c - h - a) / d, (c + h - a) / d])
    lo, hi = np.nanmax(t.min(0)), np.nanmin(t.max(0)); return max(lo, 0) < min(hi, .985)
def view(s, az, el, D, h, o):
    P, bars, G, r = body(s); f = r + np.array([0, o * s, -(1.5 + (s - 1) + h * s)])  # Roblox: 1.5 + half the root's extra height
    a, e = np.radians(az), np.radians(el)
    return f, f + D * np.array([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)])
def ndc(p, eye, f, asp):
    z = (f - eye) / np.linalg.norm(f - eye); x = np.cross(z, [0, 1, 0]); x /= np.linalg.norm(x); y = np.cross(x, z); q = p - eye; d = q @ z; t = np.tan(np.radians(FOV / 2)); return np.array([q @ x / (d * t * asp), q @ y / (d * t)]) if d > .3 else np.array([9, 9])
def check(s, az, el, D, h, o, asp):
    """list of broken rules"""
    P, bars, G, r = body(s); f, eye = view(s, az, el, D, h, o); bad = []
    if az < 75: bad.append('from the feet end (%d deg)' % az)
    if eye[1] < P['hips'][1] + 1.5: bad.append('camera low')
    for k in ('hips', 'hipsLow'):
        n = ndc(P[k], eye, f, asp)
        if abs(n[0]) < 1/3 and abs(n[1]) < 1/3: bad.append('%s in the middle third (%.2f, %.2f)' % (k, *n)); break
    for i, b in enumerate(bars):
        B = boxes(b)
        for k, p in (('face', P['face']), ('chest', P['chest']), ('hand L', b + [-G, 0, 0]), ('hand R', b + [G, 0, 0]), ('bar', b)):
            n = ndc(p, eye, f, asp)
            if abs(n[0]) > .8 or n[1] > .72 or n[1] < -.8: bad.append('%s out of view, phase %d' % (k, i))
            if any(hit(eye, p, bx) for bx in B): bad.append('%s covered, phase %d' % (k, i))
        for sd in (-1, 1):
            if abs(ndc(b + [sd * 3.9, 0, 0], eye, f, asp)[0]) > 1: bad.append('plate cut off, phase %d' % i)
    if any(np.all(np.abs(eye - c) < hh + .8) for c, hh in boxes(bars[0])): bad.append('camera inside a neighbour')
    return bad
ALL = [(s, a) for s in (.8, 1, 1.2, 1.4) for a in ASPECTS.values()]
def total(v): return [(s, round(a, 2), check(s, v[0], v[1], v[2] * (1 + (s - 1) * .8), v[3], v[4], a)) for s, a in ALL]
if __name__ == '__main__':
    old = (25, 39, 10.3, 0, 0); f, e = view(1, *old); print('TODAY', old)
    for s, a, b in total(old): print('  body %.2f screen %.2f: %s' % (s, a, '; '.join(b) or 'PASS'))
    def hips_ok(v):  # cheap test first
        for sc, asp in ALL:
            P, *_ = body(sc); f, eye = view(sc, v[0], v[1], v[2] * (1 + (sc - 1) * .8), v[3], v[4])
            for k in ('hips', 'hipsLow'):
                n = ndc(P[k], eye, f, asp)
                if abs(n[0]) < 1/3 and abs(n[1]) < 1/3: return False
        return True
    part, of = (int(x) for x in sys.argv[1:3]) if len(sys.argv) > 2 else (0, 1); C = list(itertools.product(range(80, 181, 10), range(20, 66, 5), (6, 6.75, 7.5, 8.25, 9), (0, .5, 1, 1.5), (-1, -.5, 0, .5, 1, 1.5, 2, 2.5)))[part::of]
    K = [v for v in C if hips_ok(v)]; R = []
    for v in K:
        n = len(check(1, *v, 16/9))
        if n <= 1: R.append((sum(len(b) for *_, b in total(v)), v))
    R.sort(key=lambda t: (t[0], abs(t[1][3]) + abs(t[1][4]) + abs(t[1][1] - 38) / 20)); print(len(C), 'views', len(K), 'hips ok', len(R), 'near passes', sum(n == 0 for n, _ in R), 'clean'); [print(n, v) for n, v in R[:10]]
