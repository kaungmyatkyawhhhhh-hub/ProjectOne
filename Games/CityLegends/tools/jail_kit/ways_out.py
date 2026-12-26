"""ways_out.py: can a walking player really do each way out, and how hard is it? The clocks and lights of shared/JailData.lua
(numbers read from there by eye: change both). For 60 starting moments: a player who just runs, one who waits at the right
moments (best possible), and a normal one (sees danger, reacts 0.4 s late, waits a little too long)."""
import math, random
import sys
LX, LA, LZ, LB = map(float, sys.argv[1:5]) if len(sys.argv) > 4 else (43.5, 40.5, 125, 15)   # the lamp's lying eight
S = 16.; DT = .1; rad = math.radians
ease = lambda k: (lambda k: k * k * (3 - 2 * k))(min(max(k, 0), 1)); gateAt = lambda t, a, b, c, d: ease((t - a) / (b - a)) * (1 - ease((t - c) / (d - c)))
gate = lambda i, t: gateAt((t - (0, 4)[i]) % 8, 0, .5, 4.2, 4.8)
ROOF = (-47, -19, 100, 151)
CAMS = [((22.7, 91.8), .4, 180, 17, 6, 0, 36, .17, (-32.8, 22.8, 84.8, 98.8)), ((22.7, 70), .4, 163, 38, 7.5, .3, 42, .15, (-32.8, 22.8, 57.2, 83.6)), ((-20.5, 100.1), 13.8, 98, 27, 8, 0, 46, .12, ROOF), ((-45.6, 100.1), 13.8, 72, 25, 8, .5, 46, .12, ROOF), ((-48.1, 78), 13, 180, 40, 8, .25, 42, .15, (-94.8, -48, 61.2, 94.8))]
def cam(c, t, p, less):
    (cx, cz), fl, mid, sw, ev, sh, reach, wide, r = c; x, y, z = p; up = y + 3 - fl
    if up < .5 or up > 6.5: return False
    a = rad(mid) + rad(sw) * min(max(1.25 * math.sin((t / ev + sh) * 2 * math.pi), -1), 1); far = reach
    for s in (-wide, wide):
        dx, dz = math.cos(a) - math.sin(a) * s, math.sin(a) + math.cos(a) * s
        if abs(dx) > 1e-3: far = min(far, ((r[1] if dx > 0 else r[0]) - cx) / dx)
        if abs(dz) > 1e-3: far = min(far, ((r[3] if dz > 0 else r[2]) - cz) / dz)
    far = max(far, 4.5); dx, dz = x - cx, z - cz; f = dx * math.cos(a) + dz * math.sin(a); q = abs(dz * math.cos(a) - dx * math.sin(a))
    return f > 3.5 + less and q < f * wide - less and f < far - less
def lamp(t, p, less):
    x, y, z = p
    if y + 3 > 11 or not ((-19 < x < 99.6 and 98.4 < z < 153.6) or (23 < x < 99.6 and 61.6 < z < 101)) or (-18.2 < x < -7.2 and 113 < z < 127): return False
    a = t / 13 * 2 * math.pi; return math.hypot(x - LX - LA * math.cos(a), z - LZ - LB * math.sin(2 * a)) < 9 - less
seen = lambda t, p, less=0.: lamp(t, p, less) or any(cam(c, t, p, less) for c in CAMS)
def path(pts, step=S * DT):
    out = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        n = max(1, math.ceil(math.hypot(b[0] - a[0], b[2] - a[2]) / step)); out += [tuple(a[k] + (b[k] - a[k]) * i / n for k in range(3)) for i in range(1, n + 1)]
    return out
CELL = (-39, .4, 107); C = (-28, .4, 107.4)
WAYS = dict(
  door=path([CELL, C, (-26.5, .4, 101), (-26.5, .4, 92), (12.5, .4, 92), (12.5, .4, 80), (2, .4, 72), (-12, .4, 66), (-12, .4, 55)]),
  roof=path([CELL, C, (-26, .4, 106), (-16, 0, 106), (-13, 0, 112), (-13, 0, 128), (-10.3, 0, 137.5), (-10.3, 4.7, 142), (-15, 9.4, 144.7), (-20, 13.8, 144.7), (-33, 13.8, 140), (-46, 13.8, 106), (-50, 13, 94), (-70, 13, 78), (-72, 13, 59), (-72, 0, 54)]),
  truck=path([CELL, C, (-26, .4, 106), (-16, 0, 106), (-13, 0, 116), (10, 0, 116), (48, 0, 112), (74, 0, 131), (74, 2.1, 124)]))
def can(way, t, a, b):
    if way == 'door':
        for i, (zz) in enumerate((99.4, 84.2)):
            if (a[2] - zz) * (b[2] - zz) <= 0 and a[2] != b[2] or abs(b[2] - zz) < 1.2:
                if gate(i, t) < .7: return False
    return True
def goal(way, i, n, t): return i == n - 1 and (way != 'truck' or t % 30 < 11.4 or t % 30 > 29.6)
def best(way, t0):
    """The state is (how far, how many tenths in the light): 0.3 s of light is allowed, as the server does."""
    P = WAYS[way]; n = len(P); live = {0: 0}; t = t0; k = 0
    while t < t0 + 56:
        t += DT; k += 1; new = {}; see = {}
        for i, s in live.items():
            for j in (i, min(i + 1, n - 1)):
                if j != i and not can(way, t, P[i], P[j]): continue
                if j not in see: see[j] = seen(t, P[j], .5)
                q = s + 2 if see[j] else max(0, s - 1)
                if q <= 6 and q < new.get(j, 99): new[j] = q
        live = new
        if any(goal(way, i, n, t) for i in live): return t - t0
        if not live: return None
def roof_free():
    """The roof as a floor plan: from the crates to the garage side, any way you like. How many starting moments work, how long."""
    import numpy as np
    xs, zs = np.arange(-46.4, -19, 1.6), np.arange(101, 151, 1.6); X, Z = np.meshgrid(xs, zs, indexing='ij'); out = []
    def light(t):
        L = np.zeros(X.shape, bool)
        for (cx, cz), fl, mid, sw, ev, sh, reach, wide, r in CAMS[2:4]:
            a = rad(mid) + rad(sw) * min(max(1.25 * math.sin((t / ev + sh) * 2 * math.pi), -1), 1); dx, dz = X - cx, Z - cz; f = dx * math.cos(a) + dz * math.sin(a); q = np.abs(dz * math.cos(a) - dx * math.sin(a)); L |= (f > 3.5) & (q < f * wide - .2) & (f < reach)
        return L
    for k in range(28):
        t = 1000 + k * .25; A = np.zeros(X.shape, bool); A[-1, np.abs(zs - 144.7).argmin()] = True; found = None
        for n in range(300):
            t += DT; B = A.copy(); B[1:] |= A[:-1]; B[:-1] |= A[1:]; B[:, 1:] |= A[:, :-1]; B[:, :-1] |= A[:, 1:]; A = B & ~light(t)
            if A[0, 0]: found = n * DT; break
            if not A.any(): break
        out.append(found)
    ok = [x for x in out if x]; print('roof, any line: %d of %d moments work, %.1f..%.1f s' % (len(ok), len(out), min(ok or [0]), max(ok or [0])))
def play(way, t0, rnd, wait):
    """walks on; `wait`: stops before a light that would touch them within the next 0.5 s; caught = 3 s and from the cell again."""
    P = WAYS[way]; n = len(P); i = 0; t = t0; s = 0.; times = 0; hold = 0
    while t < t0 + 56:
        t += DT; hold -= DT
        if goal(way, i, n, t): return t - t0, times
        j = min(i + 1, n - 1); ok = can(way, t, P[i], P[j]) and hold <= 0
        if wait and ok:
            ahead = [min(i + k, n - 1) for k in (1, 3, 5)]
            if any(seen(t + DT * k, P[a], -1) for k, a in zip((1, 3, 5), ahead)) and not seen(t + .3, P[i], -1): ok = False; hold = rnd.uniform(.1, .4)
        if ok: i = j
        s = s + DT if seen(t, P[i], .7) else max(0, s - DT / 2)
        if s >= .35: times += 1; i = 0; s = 0; t += 3.1
    return None, times
R = random.Random(4)
for w in WAYS:
    n = 24; T = [k * 30 / n + 1000 for k in range(n)]; b = [best(w, t) for t in T]; run = [play(w, t, R, False) for t in T]; norm = [play(w, t, R, True) for t in T]
    ok = [x for x in b if x]; f = lambda L: '%3d%% out, %4.1f s, %.1f times seen' % (100 * sum(x[0] is not None for x in L) / n, sum(x[0] or 0 for x in L) / max(1, sum(x[0] is not None for x in L)), sum(x[1] for x in L) / n)
    print('%-6s path %5.1f s | best player %3d%% %4.1f s (%.0f..%.0f) | just runs %s | careful %s' % (w, len(WAYS[w]) * DT, 100 * len(ok) / n, sum(ok) / max(1, len(ok)), min(ok or [0]), max(ok or [0]), f(run), f(norm)))
roof_free()
