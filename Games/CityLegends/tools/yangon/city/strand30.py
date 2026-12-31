"""strand30.py [quick]: the Strand hotel -> imports/sync/landmarks/sh30/new.glb and build/famous30/strand/place.json
The walk-in lobby of the old model is taken over triangle by triangle, moved back with the front. Order: strand30_tex.py, this, ot30_luau.py strand"""
import sys, pickle
from strand30_front import *
sys.path.insert(0, R + "tools")
from gltf_io import read_glb, accessor
from shapely.geometry import box as bx
from shapely import constrained_delaunay_triangles as cdt
DV, DU, DY = VF, C, 31.9 - 29.81
main(); porch()


def lobby():
    j, b = read_glb(R + "imports/sync/landmarks/strand_hotel.glb"); L = json.load(open(R + "build/landmarks/strand_hotel/place.json"))["looks"]; ca, sa = math.cos(K.A0), math.sin(K.A0); w = cell("ART", "white"); uv = ((w[0][0] + w[1][0]) / 2, (w[0][1] + w[2][1]) / 2)
    for m in j["meshes"]:
        k = m["name"].split("_")[0]
        if k not in ("CEI", "DOR", "GLD", "LMP", "MRB", "PNL", "WCK"): continue
        cx, cy, cz = [int(q) / 100 for q in m["name"].split("_")[2:5]]; pr = m["primitives"][0]; P = np.array(accessor(j, b, pr["attributes"]["POSITION"])) * (-1, 1, -1) + (cx, cy, cz); N = np.array(accessor(j, b, pr["attributes"]["NORMAL"])) * (-1, 1, -1); T = np.array(accessor(j, b, pr["indices"])).reshape(-1, 3)
        x, z = P[:, 0] - K.O[0], P[:, 2] - K.O[1]; Q = np.c_[x * ca + z * sa + DU, P[:, 1] + DY - FLOOR, -x * sa + z * ca + DV]; n_ = np.c_[N[:, 0] * ca + N[:, 2] * sa, N[:, 1], -N[:, 0] * sa + N[:, 2] * ca]; col = tuple(min(255, int(q * 1.02)) for q in L[k][1])
        for t in T:
            c = Q[t].mean(0)
            if c[2] > VF - .3: continue
            n = n_[t].mean(0); quads = [Q[i] for i in t]; tri("ART", *quads, n, [uv, (uv[0] + 1e-3, uv[1]), (uv[0], uv[1] + 1e-3)], col)
            if k == "LMP": tri("LIT", *[q + n * .06 for q in quads], n, [(cell("ART", "glow")[0][0] + .01, cell("ART", "glow")[0][1] - .01)] * 3)


def side(s):
    """west and east: arches below, square windows, arches on top; mouldings run on from the front"""
    u, x0, x1 = (U0, VB, VF) if s == "w" else (U1, -VF, -VB); e = front(u, s); n = 9; w = (x1 - x0 - 8) / n; f = (lambda i: x1 - 4 - w * (i + .5)) if s == "w" else (lambda i: x0 + 4 + w * (i + .5)); Q = [(f(i), 2.9 if i in (0, 4) else 2.1) for i in range(n)]; top(TOPW); I = range(n)
    e.wall("WAL", x0, x1, 0, -3, 19, [(x - r, x + r, 4.6, 13.6 - r, True) for x, r in Q], .7, 6); e.wall("WAL", x0, x1, 0, 19, 35.6, [(x - r, x + r, 22.6, 31.7, False) for x, r in Q], .7); e.wall("WAL", x0, x1, 0, 35.6, 50, [(x - r, x + r, 38.2, 47.2 - r, True) for x, r in Q], .7, 6)
    for x, r in Q:
        art(e, "arched", x - r, x + r, -.5, 4.6, 13.6, .4); art(e, "winG" if r > 2.5 else "winM", x - r, x + r, -.5, 22.6, 31.7, .4); art(e, "arched", x - r, x + r, -.5, 38.2, 47.2, .4)
        [trim(e, x - r - .4, x + r + .4, y - .6, y, .35, "ftbse") for y in (4.6, 22.6, 38.2)]; [e.slab("ART", [(x - .5, y), (x + .5, y), (x + .8, y + 2.2), (x - .8, y + 2.2)], 0, .45) for y in (13.0,)]
    e.box("ART", x0, x1, 0, .35, -3, 3.4, "ft", STONE); trim(e, x0, x1, 18.1, 19.0, .6)
    for a, b in [((x1 - 4, x1 - .3) if s == "w" else (x0 + .3, x0 + 4)), ((x0 + .3, x0 + 4) if s == "w" else (x1 - 4, x1 - .3)), (f(4) - w / 2 - 1.2, f(4) - w / 2 + 1.2), (f(4) + w / 2 - 1.2, f(4) + w / 2 + 1.2)]:
        e.box("WAL", a, b, 0, .5, 19, 49.4, "fse"); trim(e, a - .2, b + .2, 49.4, 50.4, .75, "ftbse"); m = (a + b) / 2; art(e, "panel", m - .9, m + .9, .57, 45.2, 47.4); e.box("WAL", a, b, 0, .6, 53.6, 56.7, "fse"); trim(e, a - .2, b + .2, 56.7, 57.2, .8, "ftbse", -1.2); trim(e, a - .2, b + .2, 52.4, 53.6, 1.2, "ftbse", .9); [trim(e, x, x + .25, 21.5, 49.4, .62, "fse", .5) for x in (a + .3, b - .55)]
    dents(e, x0, x1, .75, 51.5, 52.4)


def rest():
    side("w"); side("e"); b = front(VB); a0, a1 = -U1, -U0; top(TOPW); b.face("WAL", a0, a1, 0, -3, 50)
    for i in range(7): x = a0 + (a1 - a0) * (i + .5) / 7; [(art(b, "winM", x - 1.9, x + 1.9, .12, y, y + 7.4, .3), trim(b, x - 2.3, x + 2.3, y - .6, y, .4, "ftbse")) for y in (7.0, 23.6, 38.8)]
    ring4(U0, U1, VB, VF, 52.4, 53.6, 1.0); r = rect_ = [(front(VF, "s"), U0, U1), (front(VB), a0, a1), (front(U0, "w"), VB, VF), (front(U1, "e"), -VF, -VB)]
    for f, x0, x1 in rect_: f.face("WAL", x0, x1, 0, 50, TOPW); f.face("WAL", x0, x1, 0, TOPW, 56.2)
    ring4(U0, U1, VB, VF, 56.2, 56.7, .3); i = 1.3; I = [(U0 + i, VB + i), (U1 - i, VB + i), (U1 - i, VF - i), (U0 + i, VF - i)]; O_ = [(U0, VB), (U1, VB), (U1, VF), (U0, VF)]; N = [(0, 0, 1), (-1, 0, 0), (0, 0, -1), (1, 0, 0)]
    for k in range(4): p, q, c, d = O_[k], O_[(k + 1) % 4], I[(k + 1) % 4], I[k]; quad("ART", (p[0], 56.7, p[1]), (q[0], 56.7, q[1]), (c[0], 56.7, c[1]), (d[0], 56.7, d[1]), (0, 1, 0)); quad("WAL", (d[0], 53, d[1]), (c[0], 53, c[1]), (c[0], 56.7, c[1]), (d[0], 56.7, d[1]), N[k])
    flat("ART", U0 + i, U1 - i, VB + i, VF - i, 53.4, (150, 146, 138)); hip("ROF", U0 + 9, U1 - 9, VB + 9, VF - 9, 53.5, 60.8, 24, eave=0)


def yard():
    """cobbled drive under the porch, stone strips up to the pavements, all solid"""
    U = pickle.load(open(B + "/work/U.pkl", "rb")); free = lambda a, b, c, d: bx(a, b, c, d).difference(U.buffer(.03))
    for u, v in [(u, VF + 6.64 * k) for u in range(-57, 52, 7) for k in range(3)]:
        g = free(u, v, min(u + 7, 51.9), v + 6.64)
        for p in getattr(g, "geoms", [g]):
            for t in cdt(p).geoms: c = list(t.exterior.coords)[:3]; w = cell("ART", "pave"); X0, X1, Y0, Y1 = w[0][0], w[1][0], w[2][1], w[0][1]; tri("ART", *[(q[0], 0, q[1]) for q in c], (0, 1, 0), [(X0 + (X1 - X0) * (q[0] - u) / 7, Y0 + (Y1 - Y0) * (q[1] - v) / 6.7) for q in c])
    solid("Drive", -54.8, 50.8, -3, 0, VF, VP - 1.0)
    for a, b, c, d in [(-52, VP - 1.0, 50, -10.4)] + [(U1, v, U1 + 5, v + 18) for v in np.arange(VB, VF, 17.9)] + [(U0 - 6, v, U0, v + 18) for v in np.arange(VB, VF, 17.9)]:
        d = min(d, VF) if d < -20 or b < -40 else d; g = free(a, b, c, d); g = g.segmentize(26)
        for p in getattr(g, "geoms", [g]):
            if p.geom_type != "Polygon" or p.area < .2: continue
            for t in cdt(p).geoms: P = [(q[0], near(*q[:2]) - .06, q[1]) for q in list(t.exterior.coords)[:3]]; tri("ART", *P, (0, 1, 0), None, (172, 166, 154)); TRIS.append([round(v, 3) for q in P for v in world(q)])


def annexe(u0=112.6, u1=200.0, v0=-290.0, v1=-174.0):
    y = 1.5; h = 31
    for f, a, b in ((front(v1, "s"), u0, u1), (front(v0), -u1, -u0), (front(u0, "w"), v0, v1), (front(u1, "e"), -v1, -v0)): n = round((b - a) / 28); w = (b - a) / n; [art(f, "annw", a + w * i, a + w * i + w, 0, y, y + h - 2, .25) for i in range(n)]; f.face("WAL", a, b, 0, y + h - 2, y + h + 3); f.box("ART", a, b, 0, .3, -2, y, "ft", STONE)
    ring4(u0, u1, v0, v1, y + h - 1, y + h, .9); ring4(u0, u1, v0, v1, y + h + 2.6, y + h + 3.1, .3); hip("ROF", u0 + .2, u1 - .2, v0 + .2, v1 - .2, y + h + 1.5, y + h + 9, 30, eave=0); solid("Annexe", u0, u1, -2, y + h + 3, v0, v1)


lobby(); rest(); yard(); annexe()
if "CRM" in M: M["ART"].extend(M.pop("CRM"))
l0, l1, lv = C - 27.4, C + 27.4, VF - 43.2
for q in (("House", U0, l0, -3, 55, VB, VF), ("House", l1, U1, -3, 55, VB, VF), ("House", l0, l1, -3, 55, VB, lv), ("House", l0, l1, 15.9, 55, lv, VF), ("Floor", l0, l1, -3, 2.7, lv, VF), ("Wall", l0, C - 4.4, 2.7, 15.9, VF - 1.4, VF), ("Wall", C + 4.4, l1, 2.7, 15.9, VF - 1.4, VF), ("Wall", C - 4.4, C + 4.4, 13.4, 15.9, VF - 1.4, VF)): solid(*q)
print({k: m.tris for k, m in M.items()}, sum(m.tris for m in M.values())); M["WAL"] = split(M["WAL"], 34); M["ART"] = split(M["ART"], 60); M["ROF"] = split(M["ROF"], 70)
if "quick" not in sys.argv: bake(B + "/work", soft=("CUT",))
lamp = lambda u, y, v, r_, b, d: [*[round(q, 2) for q in world((u, y, v))], r_, b, d]; L = json.load(open(R + "build/landmarks/strand_hotel/place.json"))["lights"]; inv = lambda x, z: ((x - K.O[0]) * math.cos(K.A0) + (z - K.O[1]) * math.sin(K.A0) + DU, -(x - K.O[0]) * math.sin(K.A0) + (z - K.O[1]) * math.cos(K.A0) + DV)
lamps = [lamp(inv(q[0], q[2])[0], q[1] + DY - FLOOR, inv(q[0], q[2])[1], q[3], q[4], 0) for q in L] + [lamp(C + x, 12.4, (VF + VP) / 2 - 1, 24, 1.2, 1) for x in (-38, -21, 0, 21, 38)]
write("SH30", R + "imports/sync/landmarks/sh30", B, FLOOR, tris=TRIS, lamps=lamps, clear=[[U0 - 1, U1 + 1, VB - 1, VF, 64], [U0, U1, VF, VP, 22], [112, 200.5, -291, -173.5, 40]], cut=[], tex=dict(WAL="wal", ART="art", ROF="rof"), keep=[[-57, 53, VB - 1, -11], [110, 201, -292, -172]])
