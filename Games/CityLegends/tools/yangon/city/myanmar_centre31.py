"""myanmar_centre31.py [mall|melia|site ...]: builds the outside of Myanmar Centre (31 Dec 2026) -> imports/sync/landmarks/mc31/new.glb + place.json
Pieces: mc31_spec (plan), mc31_kit (drawing), mc31_tex (pictures), mc31_mall, mc31_melia, mc31_site. Then mc31_cut.py takes the old outside away."""
import json, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb, mc31_kit as K, mc31_spec as S
ROOT = S.ROOT; OUT = os.path.join(ROOT, "imports", "sync", "landmarks", "mc31b"); MY = os.path.join(ROOT, "build", "swarm31", "plaza_melia")


def mall():
    import mc31_mall as W
    r = S.S1; skip = [i for a, b, i in K.edges(r) if S.low(a, b)]
    for i, y in enumerate(S.L[1:4]): W.ribbon("MAL", r, y, i == 0, skip)
    # parapet: 17 high beside the corner, open slots on the west front
    mid = [i for a, b, i in K.edges(r) if S.CHL.distance(__import__("shapely").Point(*((np.array(a) + b) / 2))) < 1]; y0, y1 = S.L[3] + 13.5, 120.6; info = {}
    wf = [i for a, b, i in K.edges(r) if abs(np.hypot(*(np.array(a) - b)) - 270) < 12 and a[0] < 34720]
    s2 = skip + wf; K.band("MAL", r, y0, y0 + 9, "gra", .5, skip=s2); K.band("MAL", r, y0 + 9, y1, "gra", .5, skip=s2); K.lid("MAL", r, -.02, .5, y0, False, "gra", .5, skip)
    K.band("MAL", r, 119.9, y1, "gra", -1.5, True, skip); K.lid("MAL", r, -1.5, .5, y1, True, "gra", 1., skip); info["west"] = wf; parapet_west(r, wf, y0, y1)
    roof(r)
    m, n = W.corner(76.6, 112.); info["led"] = [m.tolist(), n.tolist()]; W.terrace(112., 120.6); W.canopy(); a, N, T, y = W.west(); info["west_letters"] = [a.tolist(), N.tolist(), T.tolist(), y]
    import mc31_melia; rt = T if -T[1] * N[0] + T[0] * N[1] > 0 else -T; mc31_melia.letters("MYANMAR PLAZA", a, rt, 3.6, .4, (232, 232, 228), y)      # stand on the west canopy
    t1 = W.tower(S.TB, 119.9, 22, 10.05, 21.6, .15, ("cold", "cold", "warm")); W.plant(S.TB, t1 - 5, 9, 16)
    t2 = W.tower(S.TA, 119.9, 22, 10.05, 21.6, .15, ("cold", "cold", "warm")); W.plant(S.TA, t2 - 5, 9, 16)
    t3 = W.tower(S.LINK, 119.9, 17, 10.05, 11, .14, ("cold", "warm")); info["tops"] = [t1, t2, t3]
    return info


def roof(r):
    """the mall's flat roof (old one had to go: it ran under the new terrace); the dome, its hedge ring and the beds stay"""
    from shapely.geometry import Polygon, Point
    from shapely import affinity
    P = Polygon(r).buffer(-1.4, join_style=2).intersection(Polygon([(34600, 27000), (35200, 27000), (35200, 27682), (34600, 27682)])); c, n = S.corner(-2, 0); t = np.array((-n[1], n[0]))
    P = P.difference(Polygon([tuple(c + t * a + n * d) for a, d in ((-43, 6), (43, 6), (43, -13), (-43, -13))])).difference(affinity.scale(Point(34813.7, 27333.4).buffer(1, 12), 46, 52))
    for q in (S.TA, S.TB, S.LINK, S.HALL): P = P.difference(Polygon(q).buffer(-.5))
    K.strips("MAL", P.buffer(0), 119.9, 60, .884, .996, 64., K.g(.82))
    a, b = np.array(S.H0), np.array(S.E1); K.wall("MAL", a, b, 104.9, 120.6, "gra", 0, (0, 1)); K.wall("MAL", a, b, 119.9, 120.6, "gra", 0, (0, -1))
    q = K.ring(S.HALL); y = 119.95; cx = np.mean(q, 0)
    for f, h in ((.9, 5.), (.7, 8.), (.35, 10.)):                        # low vaulted roof between the mall and the hotel
        p2 = [tuple(cx + (np.array(v) - cx) * f) for v in q]; pr = q if h == 5. else pr
        for i in range(len(q)): j = (i + 1) % len(q); o = K.out(q[i], q[j]); K.quad("MAL", (pr[i][0], y, pr[i][1]), (pr[j][0], y, pr[j][1]), (p2[j][0], 119.95 + h, p2[j][1]), (p2[i][0], 119.95 + h, p2[i][1]), (o[0], .7, o[1]), [(0, .99), (2, .99), (2, .9), (0, .9)], K.g(.9))
        pr, y = p2, 119.95 + h
    K.flat("MAL", pr, y, uv=lambda x, z: (x / 64, .94), col=K.g(.95))


def parapet_west(r, wf, y0, y1):
    """the west front's roof wall: a stone frame with long openings, two columns each (photo IMG_5386)"""
    q = K.move(r, .5); b2 = K.move(r, -1.)
    for i in wf:
        a, b = np.array(q[i]), np.array(q[(i + 1) % len(q)]); c, d = np.array(b2[i]), np.array(b2[(i + 1) % len(q)]); n = K.out(a, b); N = 6; o0, o1 = y0 + 5.2, y1 - 3.6; u = 0
        K.wall("MAL", a, b, y0, o0, "gra", 0); K.wall("MAL", a, b, o1, y1, "gra", .4); K.wall("MAL", c, d, o1, y1, "gra", .4, -n, [K.g(.7)] * 4)
        P = lambda f, s: (a + (b - a) * f) if s else (c + (d - c) * f)
        for y, up in ((o0, 1), (o1, -1)): K.quad("MAL", *[(P(f, s)[0], y, P(f, s)[1]) for f, s in ((0, 1), (1, 1), (1, 0), (0, 0))], (0, up, 0), [(0, .1), (5, .1), (5, .13), (0, .13)], K.g(1 if up > 0 else .5))
        f = [0, .05] + [v for j in range(1, N) for v in (.05 + .9 * j / N - .012, .05 + .9 * j / N + .012)] + [.95, 1]
        for j in range(0, len(f), 2):
            K.wall("MAL", P(f[j], 1), P(f[j + 1], 1), o0, o1, "gra", f[j] * 5, n); t = (b - a) / np.hypot(*(b - a))
            for e, s in ((j, -1), (j + 1, 1)): K.wall("MAL", P(f[e], 1), P(f[e], 0), o0, o1, "gra", 0, t * s, [K.g(.75)] * 4)
        e = [p + n * -9 for p in (a, b)]; K.quad("GLP", (e[0][0], o1 + .5, e[0][1]), (e[1][0], o1 + .5, e[1][1]), (e[1][0], o0 - 5, e[1][1]), (e[0][0], o0 - 5, e[0][1]), (n[0], 0, n[1]), [(0, .25), (6.75, .25), (6.75, .5), (0, .5)])


if __name__ == "__main__":
    want = sys.argv[1:] or ["mall", "melia", "site"]; info = {}
    if "mall" in want: info["mall"] = mall()
    if "melia" in want: import mc31_melia; info["melia"] = mc31_melia.build()
    if "site" in want: import mc31_site; info["site"] = mc31_site.build()
    os.makedirs(OUT, exist_ok=True); part = []; place = {}
    for k, m in sorted(K.M.items()):
        P = np.array(m.P, np.float32).reshape(-1, 3); lo, hi = P.min(0), P.max(0); part.append(("MC31_" + k, m)); place[k] = dict(centre=((lo + hi) / 2).round(3).tolist(), size=(hi - lo).round(3).tolist(), tris=m.tris)
        print(k, m.tris, lo.round(0), hi.round(0)); assert m.tris < 18000, k
    print("triangles", sum(v["tris"] for v in place.values()), "meshes", len(place)); glb.write_glb(os.path.join(OUT, "new.glb"), part)
    json.dump(dict(meshes=place, info=info), open(os.path.join(MY, "place.json"), "w"), indent=1)
