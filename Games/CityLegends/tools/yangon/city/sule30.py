"""sule30.py (31 Dec 2026, owner: "famous buildings should get exact identical looks as real life"): Sule Pagoda's ring of shops and
its four gates, from the photos in build/famous30/sule/real (NOTES.md there has the counts, sizes and colours).
    python tools/yangon/city/sule30.py    -> imports/sync/landmarks/sul30/{new,cut}.glb + build/famous30/sule/place.json
new.glb = ring, gates, terrace, tree. cut.glb = the two old merged meshes that also hold the stupa and the yard floor, without the old ring."""
import json, math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import sule30_kit as K  # noqa: E402
from sule30_kit import Frame, g, m, c, wall_uv, lathe, C, G  # noqa: E402
import sule30_ring as Q  # noqa: E402
from sule30_ring import S, SB, R_IN, R_CR  # noqa: E402
from sule30_gate import gate, eave, turned  # noqa: E402
from glb import write_glb  # noqa: E402
ROOT = os.path.join(HERE, "..", "..", ".."); OUT = os.path.join(ROOT, "imports", "sync", "landmarks", "sul30"); os.makedirs(OUT, exist_ok=True)
PHI = 10.56; QU = 90 - 2 * PHI; B = QU * 10.3 / (12 * 10.3 + 5 * 6.7); GW = QU * 6.7 / (12 * 10.3 + 5 * 6.7)


def crests(a0, a1, near=()):
    f, h = Q.seg(a0, a1, R_CR); w = Q.W(h, R_CR); Q.crest(f, -w, w, R_CR, skip=((-2.6, 2.6),) if near == "gable" else ())
    if near == "gable": return
    for sg in near: Q.post(f, sg * (w - 1.05), R_CR)          # sg: the side of the piece where a gable stands


def end(deg, sg, low=0.0):
    """the ring's closed end beside a gate; sg = 1: the gate lies to the right of somebody who looks at the pagoda"""
    f = Frame(deg)
    for a, b in ((R_IN, 117.0), (117.0, 128.3)):
        top = S + 10.2; f.quad("WHT", [(0, b, low), (0, a, low), (0, a, top), (0, min(b, 124.2), top)] if b < 120 else [(0, b, low), (0, a, low), (0, a, top), (0, 124.2, top)], (sg, 0, 0), wall_uv(11, top - low))
    f.quad("MSC", [(0, R_CR, S + 10.2), (0, R_IN, S + 10.2), (0, R_IN, S + 12), (0, R_CR, S + 12)], (sg, 0, 0), m("frieze", 0, 1, .02, .98))
    Q.post(f, sg * .3, R_CR)                                 # closes the corner of the crest
    s = Frame(deg, turn=90 * sg); a, b = sorted((-sg * R_CR, -sg * 110.0)); Q.crest(s, a, b, .66); Q.post(s, (a + b) / 2, .66)


def quarter(a, kinds, first=0):
    """twelve bays in six pairs, a gable wall between the pairs"""
    x = a; n = 0
    if first: Q.fin(x + .28)
    for p in range(6 - first):
        if p or first:
            Q.gable(x, x + GW, p); crests(x, x + GW, "gable"); x += GW
        Q.fin(x)
        L, R = [1] if p or first else [], [-1] if p < 5 - first else []      # clockwise = to the left for the onlooker
        Q.bay(x, x + B, kinds[n % len(kinds)], n); crests(x, x + B, L); x += B; Q.fin(x); Q.post(Frame(x), 0, R_CR); n += 1
        Q.bay(x, x + B, kinds[n % len(kinds)], n + 3); crests(x, x + B, R); x += B; Q.fin(x); n += 1
    return x


def terrace(a0, a1):
    """north-east: low yellow wall with a fence, an open flat roof behind it, the small gold shrine and the big tree"""
    n = 7; d = (a1 - a0) / n
    for i in range(n):
        f, h = Q.seg(a0 + i * d, a0 + (i + 1) * d, 130)
        for r, y0, y1, k, uv in ((130.0, 0, 4.4, "MSC", m("yel", 0, .8, 0, .9)), (121.0, 0, SB, "SHP", Q.SHOP((3, 0, 3)[i % 3]))): Q.slant(f, k, h, r, y0, r, y1, (0, 1, 0), uv)
        Q.slant(f, "MSC", h, 130.06, 0, 130.06, .9, (0, 1, 0), m("foot")); w = Q.W(h, 129.4)
        f.quad("MSC", [(-Q.W(h, 130), 130, 4.4), (Q.W(h, 130), 130, 4.4), (w, 129.4, 4.4), (-w, 129.4, 4.4)], (0, 0, 1), m("maroon", 0, 1, 0, .2)); Q.slant(f, "MSC", h, 129.4, 0, 129.4, 4.4, (0, -1, 0), m("yel", 0, .8, 0, .9))
        f.front("CUT", -w, w, 129.7, 4.4, 8.4, c("fence"))
        Q.slant(f, "MSC", h, 121.4, SB, 121.4, S + .9, (0, 1, 0), m("maroon", 0, 1, .2, .6)); Q.slant(f, "MSC", h, 120.8, 9.35, 120.8, S + .9, (0, -1, 0), m("concL"))
        for r0, r1, y, up in ((120.8, 121.4, S + .9, 1), (R_IN - .5, 120.8, 9.35, 1), (121.0, 121.4, SB, -1), (121.0, 129.4, .12, 1)):
            Q.slant(f, "MSC", h, r1, y, r0, y, (0, 0, up), m("concL") if y > 1 else m("stone"))
    f = Frame(a0 + (a1 - a0) * .72); y = 9.35; r = 113.5; t = turned(f, 0, r)
    for i in range(4): turned(f, i, r).front("MSC", -3.6, 3.6, 3.6, y, y + 7.2, m("yel", 0, .5, 0, .9))
    turned(f, 2, r).front("MSC", -1.1, 1.1, 3.66, y, y + 5.2, m("black"))
    u = 4.0; t.box("GLD", -u, u, -u, u, y + 7.2, y + 7.9, g("lace", 0, .6, 0, .7), "flrktb")
    lathe("GLD", t, 0, 0, y + 7.9, [(4.4, 0), (4.3, .9), (3.6, 1.0), (3.5, 1.9), (2.8, 2.0), (2.7, 2.9), (2.2, 3.1), (1.7, 5.6), (1.0, 7.2), (.62, 9.4), (.7, 9.8), (.3, 12.4), (.45, 12.9), (.05, 16)], 8, g("plain"), rot=math.pi / 8)
    tree(Frame(a0 + (a1 - a0) * .3), 119.0)


def tree(f, r):
    import random
    R = random.Random(3); lathe("MSC", f, 0, r, 0, [(3.0, 0), (2.1, 3), (1.8, 14)], 7, m("wood"))
    for i in range(5):
        a = i * 1.257 + .4; p, q = (0, r, 11 + i * .5), (9 * math.sin(a), r + 7 * math.cos(a), 24 + 2 * (i % 3)); w = .9
        for d in ((w, 0), (0, w)): f.quad("MSC", [(p[0] - d[0], p[1] - d[1], p[2]), (p[0] + d[0], p[1] + d[1], p[2]), (q[0] + d[0] * .4, q[1] + d[1] * .4, q[2]), (q[0] - d[0] * .4, q[1] - d[1] * .4, q[2])], (d[1], d[0], .1), m("wood"))
    for i in range(190):
        a = R.uniform(0, 6.28); e = math.acos(R.uniform(-.75, 1)); q = R.uniform(.55, 1); u, v, y = 18 * q * math.sin(e) * math.sin(a), 16 * q * math.sin(e) * math.cos(a), 27 + 13 * q * math.cos(e)
        s = R.uniform(4.2, 6.2); t = R.uniform(0, 3.14); k = R.uniform(-.5, .5); du, dr = math.cos(t) * s, math.sin(t) * s; lu, lr = -math.sin(t) * k * s, math.cos(t) * k * s; z = s * .85
        f.quad("TRE", [(u - du - lu, r + v - dr - lr, y - z), (u + du - lu, r + v + dr - lr, y - z), (u + du + lu, r + v + dr + lr, y + z), (u - du + lu, r + v - dr + lr, y + z)], (-math.sin(t), math.cos(t), .2), c("leaf"))


KIND = [(0, 1, 2, 0, 1, 0, 1, 1, 0, 2, 1, 0), (1, 0, 0, 1, 2, 1, 0, 1, 0, 0, 1, 1), (0, 0, 1, 2, 1, 0, 1, 0, 1, 1, 0, 1), (1, 1, 0, 1, 0, 0, 2, 1, 0, 1, 1, 0)]


def cut():
    """the old stupa and yard floor again from their own script, the floor now ends under the new ring"""
    sys.path.insert(0, os.path.join(HERE, "..", "landmarks3d")); import sule3d as O; from shapely.geometry import Point, Polygon; from pagoda_lib import PGeo, _meshes, world_fn
    P = json.load(open(os.path.join(ROOT, "build", "landmarks", "sule", "place.json"))); X0, Y0, Z0 = P["X0"], P["Y0"], P["Z0"]
    keep = {}; pl = lambda r: Point((C[0] - X0) / 3, -(C[1] - Z0) / 3).buffer(r / 3, 24)
    q = PGeo(); O.stupa(q); shr = []; k_ = 1.0
    from shapely import affinity
    for i in range(8):
        tm = O.ROT + 2 * math.pi * (i + .5) / 8; r = O.A0 + 2.3; sq = Polygon([(-2, -2), (2, -2), (2, 2), (-2, 2)])
        shr.append(affinity.translate(affinity.rotate(sq, math.degrees(tm - math.pi / 2), origin=(0, 0)), r * math.cos(tm), r * math.sin(tm)))
    O.platform(q, pl(R_IN + .9), [], shr, [])
    named = [(n, x) for n, x in _meshes(q, world_fn(X0, Y0, Z0), "cut") if n[:4] in ("GLD_", "MAR_")]
    out = write_glb(os.path.join(OUT, "cut.glb"), [("CUT_" + n[:3], x) for n, x in named]); return out, [X0, Y0, Z0]


def main():
    for i in range(4): gate(90 * i)
    e = quarter(90 - PHI - 4 * B - 2 * GW, KIND[0], 4); terrace(PHI, 90 - PHI - 4 * B - 2 * GW); end(e, -1); end(90 - PHI - 4 * B - 2 * GW, 1)
    for i in (1, 2, 3): e = quarter(90 * i + PHI, KIND[i]); end(90 * i + PHI, 1); end(e, -1)
    info = write_glb(os.path.join(OUT, "new.glb"), [("SU30_" + k, v) for k, v in sorted(K.M.items())]); ci, old = cut()
    row = lambda n, v: dict(n=n, k=n.split("_")[1], c=[round(x, 3) for x in v["centre"]], s=[round(x, 3) for x in v["size"]], t=v["tris"])
    d = dict(C=C, G=G, old=old, new=[row(n, v) for n, v in info.items()], cut=[row(n, v) for n, v in ci.items()])
    json.dump(d, open(os.path.join(ROOT, "build", "famous30", "sule", "place.json"), "w"), indent=0)
    for r in d["new"] + d["cut"]: print(r["n"], r["t"], r["c"], r["s"])
    print("triangles", sum(r["t"] for r in d["new"]), "meshes", len(d["new"]))
    import numpy as np
    rr = max(max(np.hypot(p[0] - C[0], p[2] - C[1]) for p in x.P) for x in K.M.values()); print("furthest from the middle", round(float(rr), 2))


if __name__ == "__main__": main()
