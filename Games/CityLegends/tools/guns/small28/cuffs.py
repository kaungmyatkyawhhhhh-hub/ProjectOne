"""Handcuffs: our own design, built like real ones. Two plates and a lock case per cuff, one toothed jaw on a rivet at the far end, swivel eyes, a real chain.
Parts: Handcuffs (first cuff shut round the hand, chain, second cuff's fixed half), CuffJaw (second cuff's jaw, standing open).
The cuffs are drawn flat: u = along the chain, v = across; the first cuff's middle is 0,0 and the second one's is at u = SPAN, turned round."""
from shape import *
import look
SPAN, OPEN = 12.96, 34.                       # as today: the distance between the two middles, how far the jaw stands open
C1, TILT = (0, -.333, -3.066), 18.            # the first middle, and how far the pair hangs down in front of the hand
R0, R1 = 2.60, 3.42                           # inside and outside of the ring
PIN = (-2.42, 1.86)                           # the jaw's rivet, at the far end


def materials():
    look.make('steel', look.metal((.58, .56, .515), (.76, .74, .70), (.15, .27), .56, .15, .9, .38, .0010, tint=(.46, .43, .39), seed=2, flake=.065)); look.make('jaw', look.metal((.56, .54, .50), (.72, .71, .69), (.14, .25), .60, .14, .9, .32, .0008, brush=(12, 12, 12), tint=(.44, .41, .37), seed=6, flake=.05))
    look.make('dark', look.metal((.27, .265, .255), (.60, .59, .57), (.28, .44), .60, .22, .6, .8, .001, tint=(.17, .12, .08), seed=8)); look.make('rivet', look.metal((.48, .475, .46), (.74, .73, .71), (.18, .3), .55, .16, .6, .3, seed=4)); look.make('inner', look.flat((.018, .016, .015), .6, .4))


pol = lambda r, a: (r * math.cos(math.radians(a)), r * math.sin(math.radians(a)))


def ring(r0, r1, a0, a1, n):
    """A bent band as an outline; round at the start."""
    out = [(*pol(r1, a0 + (a1 - a0) * i / n), 1) for i in range(n + 1)]; return out + [(*pol(r0, a1 + (a0 - a1) * i / n), 1) for i in range(n + 1)]


def flat(outline, lo, hi, **k):
    """slab wants (z, y): u runs to the muzzle, so z = -u."""
    return slab([(-p[0], p[1], *p[2:]) for p in outline], lo, hi, **k)


def tube(path, r, mat, n=8):
    """A round bar bent along a closed path of (x, u, v)."""
    P = [b(x, v, -u) for x, u, v in path]; N = len(P); bm = bmesh.new(); mid = sum(P, V((0, 0, 0))) / N; R = []
    for i in range(N):
        d = (P[(i + 1) % N] - P[i - 1]).normalized(); o = (P[i] - mid); o = (o - d * o.dot(d)).normalized(); w = d.cross(o); R.append([bm.verts.new(P[i] + (o * math.cos(6.28319 * k / n) + w * math.sin(6.28319 * k / n)) * r) for k in range(n)])
    for i in range(N):
        for k in range(n): bm.faces.new((R[i][k], R[i][(k + 1) % n], R[(i + 1) % N][(k + 1) % n], R[(i + 1) % N][k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); me = bpy.data.meshes.new('tube'); bm.to_mesh(me); bm.free(); return finish(me, 'tube', mat)


def link(u, long, wide, r, flat_, tilt=0., n=7, k=6):
    """One chain link round u; flat_ = it lies in the cuffs' plane, else it stands across it."""
    s = long / 2 - wide / 2; q = [(s + wide / 2 * math.sin(math.pi * i / k), wide / 2 * math.cos(math.pi * i / k)) for i in range(k + 1)]; q += [(-a, -c) for a, c in q]
    t = math.radians(tilt); return tube([((0, u + a, c) if flat_ else (c * math.cos(t), u + a, c * math.sin(t))) for a, c in q], r, 'dark', n)


def place(o, second=False, turn=0.):
    """From the drawing to the hand."""
    M = Matrix.Translation(b(*C1)) @ Matrix.Rotation(math.radians(-TILT), 4, 'X')
    if turn: p = b(0, PIN[1], -PIN[0]); M2 = Matrix.Translation(p) @ Matrix.Rotation(math.radians(turn), 4, 'X') @ Matrix.Translation(-p)
    else: M2 = Matrix.Identity(4)
    if second: M = M @ Matrix.Translation(b(0, 0, -SPAN)) @ Matrix.Rotation(math.pi, 4, 'Z')
    o.data.transform(M @ M2); return o


CASE = [(1.52, 2.96), (2.15, 3.12), (2.9, 2.92), (3.5, 2.42), (3.78, 1.75), (4.02, 1.2), (4.5, .78), (4.62, .3), (4.62, -.35), (4.48, -.85), (3.98, -1.35), (3.55, -2.1), (2.75, -2.86), (1.75, -3.18), (.95, -3.29, 1), (.72, -2.50, 1), (1.62, -2.04), (2.32, -1.18), (2.60, 0), (2.38, 1.05), (1.80, 1.88), (1.40, 2.4)]


def half():
    """The fixed half: two plates with a slot between them for the jaw, thicker at the lock."""
    L = []; a = math.degrees(math.atan2(PIN[1], PIN[0]))
    eye = lambda r: [(PIN[0] + r * math.cos(t), PIN[1] + r * math.sin(t), 1) for t in [math.radians(a - 70 - 28 * i) for i in range(9)]]
    for s in (-1, 1):
        X = lambda p, q: (p, q) if s > 0 else (-q, -p); band = flat(ring(R0, R1, a + 3, 292, 20), *X(.17, .40), bev=.055, mat='steel', res=1, n=1); pad = lathe((s * .17, PIN[1], -PIN[0]), (s, 0, 0), [(.50, 0), (.50, .18), (.45, .232), (0, .232)], 'steel', 20); case = flat(CASE, *X(.17, .60), bev=.10, mat='steel', res=2, n=3); p = weld(case, band, pad)
        # the rounded step where the plates meet the case, pins of the lock
        p = cut(p, lathe((s * .3, .62, -3.62), (s, 0, 0), [(.21, 0), (.21, .5)], 'inner', 12)); L += [lathe((s * .3, .62, -3.62), (s, 0, 0), [(.19, 0), (.19, .29), (.14, .325), (0, .33)], 'rivet', 12)]
        for u, v in ((2.35, 2.42), (2.05, -2.45), (3.05, -1.9)): p = cut(p, lathe((s * .5, v, -u), (s, 0, 0), [(.155, 0), (.155, .5)], 'inner', 10)); L.append(lathe((s * .45, v, -u), (s, 0, 0), [(.135, 0), (.135, .13), (.10, .165), (0, .17)], 'rivet', 10))
        if s < 0:      # the keyhole: a round hole with its post, and the slot below it
            p = cut(p, [lathe((-1, -.55, -3.42), (1, 0, 0), [(.235, 0), (.235, .72)], 'inner', 18), box(-1, -.28, -1.02, -.6, -3.50, -3.34, 'inner')]); L += [lathe((-.25, -.55, -3.42), (-1, 0, 0), [(.075, 0), (.075, .31), (.05, .34), (0, .34)], 'dark', 10)]
        else: p = cut(p, box(.45, 1, -.95, -.50, -3.50, -3.36, 'inner', turn=20))
        L.append(p)
        L.append(lathe((s * .36, PIN[1], -PIN[0]), (s, 0, 0), [(.27, 0), (.27, .07), (.21, .15), (.10, .185), (0, .19)], 'rivet', 16))
    # what shuts the case: a strip between the plates along its outer side, and the swivel eye
    out = [q for q in CASE[2:14]]; inn = [(q[0] - .30 * (1 if q[0] > 2 else .4), q[1] * .88, 1) for q in reversed([(p[0], p[1]) for p in out])]; L.append(flat([(p[0] - .07, p[1] * .98, 1) for p in out] + inn, -.175, .175, bev=.01, mat='dark', res=0, n=1))
    L += [lathe((0, 0, -4.50), (0, 0, -1), [(.34, 0), (.34, .16), (.28, .22), (.17, .22), (.17, .42), (0, .42)], 'dark', 14)]
    return L


def jaw():
    """The jaw: a single thick arm, teeth outside at its free end."""
    a = math.degrees(math.atan2(PIN[1], PIN[0])); e = -14; n = 22; r0, r1 = R0 + .06, R1 - .10; O = []
    for i in range(n + 1): O.append((*pol(r1 if i > 1 else r1 + .0, a - 2 - (a - 2 - 46) * i / n), 1))
    t0 = 46; step = (t0 - e) / 15
    for i in range(15): O += [(*pol(r1 - .17, t0 - step * (i + .12)), 1), (*pol(r1 + .02, t0 - step * (i + .92)), 1)]
    O += [(*pol(r1 - .24, e - 1.5), 1), (*pol(r0 + .16, e - 2.5), 1)]; O += [(*pol(r0, e + (a - 2 - e) * i / n), 1) for i in range(n + 1)]
    j = flat(O, -.145, .145, bev=.035, mat='jaw', res=0, n=1); return weld(j, lathe((-.145, PIN[1], -PIN[0]), (1, 0, 0), [(.44, 0), (.47, .03), (.47, .26), (.44, .29)], 'jaw', 20))


def build():
    materials(); A = [place(o) for o in half()] + [place(jaw())] + [place(o, True) for o in half()]
    ua, ub = 5.08, SPAN - 5.08; w = .115; A += [place(link(5.12, .74, .66, w, True)), place(link(SPAN - 5.12, .74, .66, w, True))]; n = 3; a, z = 5.12 + .37 - 2 * w * .5, SPAN - 5.12 - .37 + 2 * w * .5; p = (z - a) / n; L_ = p + 2 * w + .10
    A += [place(link(a + p * (i + .5), L_, .60, w, i == 1, 12 * (i - 1))) for i in range(n)]
    return [join(A, 'Handcuffs'), join([place(jaw(), True, OPEN)], 'CuffJaw')]


def at(u, v, second=True):
    M = Matrix.Translation(b(*C1)) @ Matrix.Rotation(math.radians(-TILT), 4, 'X')
    if second: M = M @ Matrix.Translation(b(0, 0, -SPAN)) @ Matrix.Rotation(math.pi, 4, 'Z')
    q = M @ b(0, v, -u); return (round(q.x, 4), round(q.z, 4), round(-q.y, 4))


BUDGET, MOVED = {}, dict(CuffJaw=(0, 0, -60))
POINTS = dict(Grip=(0, 0, 0), OffHand=at(3.42, -2.4), Muzzle=at(0, 0))
PARTS = dict(CuffJaw=dict(pivot=at(*PIN), move='turn about X by shut_deg to shut; the rivet is at the far end now, as on real ones', shut_deg=OPEN))
VIEW = dict(side=-1, roll=0, dist=33., lens=40, desk=(.17, .20, .33), weave=105., flash=0, window=26000, sun=2.5, folds=1, room=.4, look='Medium High Contrast', lies=.62)
