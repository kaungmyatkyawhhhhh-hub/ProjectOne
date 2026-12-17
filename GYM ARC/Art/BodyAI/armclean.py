# (18 Dec, owner: "this guy hand is messed up") the AI forearms are badly cut: detached lobes (a disc of hand / thigh at the
# wrist, stage 1.0), folds of elbow. Each LowerArm hi becomes a clean tube that follows its own main column: horizontal
# slices every STEP, in each slice the outline nearest the slice above (top = the elbow), its convex hull as a star of
# N radii round its centre, radii + centres smoothed along the arm, capped. Length and size stay the original's.
# Originals: <part>_hi.obj.orig. (A voxel opening was tried first: it ate half the arm incl. the wrist.)
import sys, os, shutil, numpy as np, trimesh
from scipy.ndimage import gaussian_filter1d
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union
D = sys.argv[1]; STEP = .03; N = 40; SIG = float(os.environ.get('SIG', 2.0))
ang = np.linspace(0, 2 * np.pi, N, endpoint=False)
PART = os.environ.get('PART', 'LowerArm')
for side in ('Right', 'Left'):
    p = os.path.join(D, side + PART + '_hi.obj')
    if not os.path.exists(p + '.orig'): shutil.copy(p, p + '.orig')
    m = trimesh.load(p + '.orig', file_type='obj', process=True, force='mesh')
    y0, y1 = m.bounds[0][1] + .01, m.bounds[1][1] - .01
    ys = np.arange(y1, y0, -STEP)
    rows, prev = [], None
    for y in ys:
        sec = m.section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0])
        if sec is None: continue
        polys = []
        for ent in sec.discrete:
            if len(ent) >= 4:
                pg = Polygon(ent[:, [0, 2]]).buffer(0)
                if pg.area > 1e-4: polys.append(pg)
        if not polys: continue
        pieces = list(unary_union(polys).geoms) if unary_union(polys).geom_type == 'MultiPolygon' else [unary_union(polys)]
        if prev is None: pick = max(pieces, key=lambda g: g.area)
        else:
            near = [g for g in pieces if g.distance(Point(prev)) < .15]
            pick = max(near or pieces, key=lambda g: g.area if near else -g.distance(Point(prev)))
        if prev is not None and len(rows) >= 6:  # keep to the straight arm line fitted so far
            Yk = np.array([r[0] for r in rows]); Ck = np.array([r[1] for r in rows])
            line = np.array([np.polyval(np.polyfit(Yk, Ck[:, k], 1), y) for k in (0, 1)])
            near = [g for g in pieces if g.distance(Point(line)) < .05]
            pick = max(near or [pick], key=lambda g: g.area)
            pick = pick.intersection(Point(line).buffer(max(.05, np.median([r[2].max() for r in rows]) * 1.15)))
            if pick.is_empty or pick.geom_type not in ('Polygon', 'MultiPolygon'): continue
        hull = pick.convex_hull; c = np.array(hull.centroid.coords[0])
        rad = []
        ring = np.array(hull.exterior.coords)
        for a in ang:
            d = np.array([np.cos(a), np.sin(a)])
            # ray from c to the hull ring
            best = 0
            for i in range(len(ring) - 1):
                p0, p1 = ring[i] - c, ring[i + 1] - c
                M = np.array([d, p0 - p1]).T
                if abs(np.linalg.det(M)) < 1e-9: continue
                t, u = np.linalg.solve(M, p0)
                if t > 0 and 0 <= u <= 1: best = max(best, t)
            rad.append(best)
        rows.append((y, c, np.array(rad))); prev = c
    Y = np.array([r[0] for r in rows]); C = np.array([r[1] for r in rows]); R = np.array([r[2] for r in rows])
    # a forearm is straight: centres on a line fitted to the elbow half (the wrist end is where the lobes are)
    up = Y >= np.median(Y)
    C = np.stack([np.polyval(np.polyfit(Y[up], C[up, k], 1), Y) for k in (0, 1)], 1)
    # the elbow flange (top slices much wider than the arm): cap each angle at 1.1 x its median along the arm
    R = np.minimum(R, np.median(R, axis=0, keepdims=True) * 1.1)
    if PART == 'LowerLeg':  # (owner: "his legs look weird") a calf is widest in its upper third and narrows to the ankle
        t = np.linspace(0, 1, len(Y))  # 0 = knee (rows go top -> bottom)
        prof = np.where(t < .35, 1.0, 1.0 - .4 * (t - .35) / .65)[:, None]
        top = R[t < .35].max(axis=0, keepdims=True)
        R = np.minimum(R, top * prof)
    R = gaussian_filter1d(R, SIG, axis=0, mode='nearest')
    R = gaussian_filter1d(R, 1.0, axis=1, mode='wrap')
    V = []
    for y, c, r in zip(Y, C, R):
        for a, rr in zip(ang, r): V.append([c[0] + rr * np.cos(a), y, c[1] + rr * np.sin(a)])
    V = np.array(V); F = []
    for i in range(len(Y) - 1):
        for j in range(N):
            a, b = i * N + j, i * N + (j + 1) % N; c2, d2 = a + N, b + N
            F += [[a, c2, b], [b, c2, d2]]
    top = len(V); V = np.vstack([V, [C[0][0], Y[0], C[0][1]], [C[-1][0], Y[-1], C[-1][1]]]); bot = top + 1
    for j in range(N):
        F.append([top, j, (j + 1) % N]); k = (len(Y) - 1) * N; F.append([bot, k + (j + 1) % N, k + j])
    out = trimesh.Trimesh(V, np.array(F), process=True)
    if out.volume < 0: out.invert()
    out = out.subdivide().subdivide()
    out.export(p)
    print(side, 'slices', len(Y), 'vol %.3f -> %.3f' % (m.volume, out.volume), 'y %.2f..%.2f (was %.2f..%.2f)' % (out.bounds[0][1], out.bounds[1][1], m.bounds[0][1], m.bounds[1][1]))
